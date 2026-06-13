import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/database.dart';
import 'package:car_manager/services/car_service.dart';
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
    : cars = json['cars'] as List<Car>,
      transactions = json['transactions'] as List<TransactionWithDetails>,
      insurances = json['insurances'] as List<InsuranceData>; // todo remake fromJson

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
      
    }
  }

}