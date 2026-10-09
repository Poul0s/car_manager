import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/database.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';

class ExportFormat {
  List<Car> cars;
  List<TransactionWithDetails> transactions;
  List<InsuranceData> insurances;

  ExportFormat({
    required this.cars,
    required this.transactions,
    required this.insurances,
  });

  ExportFormat.fromJson(Map<String, dynamic> json)
    : cars = (json['cars'] as List).map((e) => Car.fromJson(e)).toList(),
      transactions = (json['transactions'] as List).map((e) => TransactionWithDetails.fromJson(e)).toList(),
      insurances = _parseInsurances(json['insurances']);

  /// Lit les assurances d'un export en tolérant les anciens formats
  /// (liste absente, colonnes company / type / renewalPrice manquantes, valeurs nulles).
  /// Une entrée inexploitable (sans id, voiture ou date de début) est ignorée plutôt que de faire échouer l'import.
  static List<InsuranceData> _parseInsurances(dynamic raw) {
    if (raw is! List) return [];

    final result = <InsuranceData>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final json = Map<String, dynamic>.from(entry);

      if (json['id'] == null || json['carId'] == null || json['firstPayment'] == null) continue;

      json['company'] = (json['company'] ?? '').toString().trim();
      json['type'] = (json['type'] ?? '').toString().trim();
      if ((json['company'] as String).length > 32) json['company'] = (json['company'] as String).substring(0, 32);
      if ((json['type'] as String).length > 32) json['type'] = (json['type'] as String).substring(0, 32);
      json['price'] ??= 0.0;
      json['active'] ??= true;

      try {
        result.add(InsuranceData.fromJson(json));
      } catch (_) {
        // entrée corrompue : on l'ignore
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() => {
    'cars': cars.map((e) => e.toJson()).toList(),
    'transactions': transactions.map((e) => e.toJson()).toList(),
    'insurances': insurances.map((e) => e.toJson()).toList(),
    'version': 1 // a incrementer a chaque changement majeur de formattage
  };
}

class ExportService {
  final AppDatabase _db;
  final CarService  _carService;

  ExportService(this._db, this._carService);

  Future<void> exportData() async {
    const String exportFileName = 'car_manager_export.json';


    
    final ExportFormat exportData = await _db.transaction(() async {
      final cars = await _carService.getAllCars();
      final transactions = await _carService.getCarTransactions(null);
      final insurances = await _db.select(_db.insurance).get();

      

      return ExportFormat(
        cars: cars,
        transactions: transactions,
        insurances: insurances,
      );
    });

    final jsonValue = jsonEncode(exportData.toJson());

    final Uint8List fileData = Uint8List.fromList(jsonValue.codeUnits);
    // await textFile.saveTo(result.path);
    await FilePicker.saveFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
      fileName: exportFileName,
      bytes: fileData
    );
  }




  Future<void> importData() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: false
    );

    if (result != null && result.count == 1) {
      final file = File(result.files.single.path!);
      final String jsonString = utf8.decode(file.readAsBytesSync());
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      final ExportFormat importData = ExportFormat.fromJson(jsonData);

      final Map<int, int> mapIdCar = {};
      final Map<int, int> mapIdInsurance = {};


      await _db.transaction(() async {

        for (Car car in importData.cars) {
          final int id = await _db.into(_db.cars).insert(car.toCompanion(true).copyWith(id: Value.absent()));
          mapIdCar[car.id] = id;
        }

        for (InsuranceData insurance in importData.insurances) {
          final int? newCarId = mapIdCar[insurance.carId];

          if (newCarId != null) {
            final int id = await _db.into(_db.insurance).insert(insurance.toCompanion(true).copyWith(carId: Value(newCarId), id: Value.absent()));
            mapIdInsurance[insurance.id] = id;
          }
        }

        for (TransactionWithDetails transaction in importData.transactions) {
          final int? newCarId = mapIdCar[transaction.transaction.carId];

          if (newCarId != null) {
            final transactionCompanion = transaction.transaction.toCompanion(true).copyWith(carId: Value(newCarId), id: Value.absent());
            final int newTransactionId = await _db.into(_db.transactions).insert(transactionCompanion);
            

            // ... complete transaction
            if (transaction is FuelTransaction) {
              final fuelCompanion = transaction.fuel.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.fuelHistory).insert(fuelCompanion);
            } else if (transaction is MaintenanceTransaction) {
              final maintenanceCompanion = transaction.maintenance.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.maintenances).insert(maintenanceCompanion);
            } else if (transaction is InsuranceTransaction) {
              if (mapIdInsurance.containsKey(transaction.insurance.insuranceId)) {
                final insuranceCompanion = transaction.insurance.toCompanion(true).copyWith(transactionId: Value(newTransactionId), insuranceId: Value(mapIdInsurance[transaction.insurance.insuranceId]));
                await _db.into(_db.insuranceHistory).insert(insuranceCompanion);
              }
            } else if (transaction is RawTransaction) {
              // nothing to do
            } else {
              // Handle unknown transaction type
            }
          }
          // throw Exception('rollback import data');
        }
      });
    }
  }

}