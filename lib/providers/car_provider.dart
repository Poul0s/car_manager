import 'package:car_manager/database.dart';
import 'package:car_manager/gen_db_test.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

class CarProvider extends ChangeNotifier {
  final AppDatabase _db;
  final CarService _carService;

  List<Car> _cars = [];
  bool _isLoading = true;

  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  int get numberOfCars => _cars.length;
  AppDatabase get db => _db;
  CarService get reader => _carService;

  CarProvider(this._db, this._carService) {
    _loadData();
  }

  Future<void> _loadData() async {
    // _isLoading = true; // todo a gerer maybe ?
    // notifyListeners();
    _cars = await _carService.getAllCars();
    _isLoading = false;
    notifyListeners(); // ← notifie les widgets qui écoutent
  }

  Future<void> addDebugCar() async {
    await gen_db_test(_db);
    _cars = await _db.select(_db.cars).get();
    notifyListeners();
  }

  Future<void> addCar(CarsCompanion car) async {
    Car newCar = await _db.into(_db.cars).insertReturning(car);
    _cars.add(newCar);
    notifyListeners();
  }

  Future<void> updateCar(Car car) async {
    await _db.update(_db.cars).replace(car);
    int index = _cars.indexWhere((c) => c.id == car.id);
    if (index != -1) {
      _cars[index] = car;
    }
    notifyListeners();
  }

  Future<void> deleteCar(int id) async {
    await (_db.delete(_db.cars)..where((c) => c.id.equals(id))).go();
    _cars.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<bool> addFuelEntry(int carId, TransactionsCompanion transaction, FuelHistoryCompanion fuelHistory) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!)) {
        error = true;
      } else {
        final transactionId = await _db.into(_db.transactions).insert(transaction);
        await _db.into(_db.fuelHistory).insert(fuelHistory.copyWith(transactionId: Value(transactionId)));
      }
    });
    notifyListeners();
    return error;
  }
  Future<bool> updateFuelEntry(int transactionId, TransactionsCompanion transaction, FuelHistoryCompanion fuelHistory) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!, exceptTransactionId: transactionId)) {
        error = true;
      } else {
        await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
        await _db.update(_db.fuelHistory).replace(fuelHistory.copyWith(transactionId: Value(transactionId)));
      }
    });
    notifyListeners();
    return error;
  }

  Future<bool> addMaintenanceEntry(int carId, TransactionsCompanion transaction, MaintenancesCompanion maintenance) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!)) {
        error = true;
      } else {
        final transactionId = await _db.into(_db.transactions).insert(transaction);
        await _db.into(_db.maintenances).insert(maintenance.copyWith(transactionId: Value(transactionId)));
      }
    });
    notifyListeners();
    return error;
  }
  Future<bool> updateMaintenanceEntry(int transactionId, TransactionsCompanion transaction, MaintenancesCompanion maintenance) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!, exceptTransactionId: transactionId)) {
        error = true;
      } else {
        await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
        await _db.update(_db.maintenances).replace(maintenance.copyWith(transactionId: Value(transactionId)));
      }
    });
    notifyListeners();
    return error;
  }

  Future<bool> checkDateMileageCorrect(int carId, DateTime date, int kilometers, {int? exceptTransactionId}) async {
    bool error = false;
    final r = await (_db.select(_db.transactions)..where((t) =>
      t.carId.equals(carId) & t.kilometers.isNotNull() & (exceptTransactionId != null ? t.id.equals(exceptTransactionId).not() : Constant(true)) &
        (
          (t.date.isBiggerThan(Constant(date)) & t.kilometers.isSmallerThan(Constant(kilometers))) |
          (t.date.isSmallerThan(Constant(date)) & t.kilometers.isBiggerThan(Constant(kilometers)))
        )
    )..limit(1)).get();
    if (r.isNotEmpty) {
      error = true;
    }
    return error;
  }


  Future<void> deleteTransaction(int transactionId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(transactionId))).go();
    });
    notifyListeners();
  }


  Future<void> exportData() async {
    final exportService = ExportService(_db, _carService);
    await exportService.exportData();
  }

  Future<void> importData() async {
    final exportService = ExportService(_db, _carService);
    await exportService.importData();
    await _loadData(); // Reload data after import
  }
}