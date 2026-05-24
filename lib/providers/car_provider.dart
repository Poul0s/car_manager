import 'package:car_manager/database.dart';
import 'package:car_manager/gen_db_test.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

class CarProvider extends ChangeNotifier {
  final AppDatabase _db;

  List<Car> _cars = [];
  bool _isLoading = true;

  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  int get numberOfCars => _cars.length;
  AppDatabase get db => _db;

  CarProvider(this._db) {
    _loadData();
  }

  Future<void> _loadData() async {
    _cars = await _db.select(_db.cars).get();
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



  Future<List<TransactionWithDetails>> getCarTransactions(int carId, {DateTime? from, DateTime? to, bool dateAsc = false}) async {
    Expression<bool> filter = _db.transactions.carId.equals(carId);
    if (from != null) {
      filter = filter & _db.transactions.date.isBiggerOrEqual(Constant(from));
    }
    if (to != null) {
      filter = filter & _db.transactions.date.isSmallerOrEqual(Constant(to));
    }
    final r = await (_db.select(_db.transactions)
        .join([
          leftOuterJoin(
            _db.fuelHistory,
            _db.fuelHistory.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.maintenances,
            _db.maintenances.transactionId.equalsExp(_db.transactions.id),
          ),
          // ...
        ])..where(filter)..orderBy([
          dateAsc ? OrderingTerm.asc(_db.transactions.date) : OrderingTerm.desc(_db.transactions.date)
          ])).get();


    return r.map((row) {
      final transaction = row.readTable(_db.transactions);
      final fuel = row.readTableOrNull(_db.fuelHistory);
      final maintenance = row.readTableOrNull(_db.maintenances);
      // ...

      if (fuel != null) {
        return FuelTransaction(transaction, fuel);
      }
      if (maintenance != null) return MaintenanceTransaction(transaction, maintenance);
      // ...
      return RawTransaction(transaction);
    }).toList();
  }

  Future<List<TransactionWithDetails>> getCarTransactionsInPeriodWithAnnexes(int carId, DateTime from, DateTime to) async {
    List<TransactionWithDetails> transactions = await getCarTransactions(carId, from: from, to: to, dateAsc: true);
    
    final fullFuelBefore = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])
    ..where(_db.transactions.carId.equals(carId) & _db.transactions.date.isSmallerThan(Constant(from)))
    ..orderBy([OrderingTerm.desc(_db.transactions.date)])
    ..limit(1)
    ).get();
    if (fullFuelBefore.isNotEmpty) {
      final transaction = fullFuelBefore.first.readTable(_db.transactions);
      final fuel = fullFuelBefore.first.readTable(_db.fuelHistory);

      final fuelBeforeBetween = await (_db.select(_db.fuelHistory).join([
        innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
      ])
      ..where(_db.transactions.carId.equals(carId)
        & _db.transactions.date.isBiggerThan(Constant(transaction.date)) & _db.transactions.date.isSmallerThan(Constant(from)))
      ..orderBy([OrderingTerm.asc(_db.transactions.date)])
      ).get();

      transactions.insert(0, FuelTransaction(transaction, fuel));
      transactions.insertAll(1, fuelBeforeBetween.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))));
    }

    final fullFuelAfter = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])
    ..where(_db.transactions.carId.equals(carId) & _db.transactions.date.isBiggerThan(Constant(to)))
    ..orderBy([OrderingTerm.asc(_db.transactions.date)])
    ..limit(1)
    ).get();
    if (fullFuelAfter.isNotEmpty) {
      final transaction = fullFuelAfter.first.readTable(_db.transactions);
      final fuel = fullFuelAfter.first.readTable(_db.fuelHistory);

      final fuelAfterBetween = await (_db.select(_db.fuelHistory).join([
        innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
      ])
      ..where(_db.transactions.carId.equals(carId)
        & _db.transactions.date.isBiggerThan(Constant(to)) & _db.transactions.date.isSmallerThan(Constant(transaction.date)))
      ..orderBy([OrderingTerm.asc(_db.transactions.date)])
      ).get();

      transactions.addAll(fuelAfterBetween.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))));
      transactions.add(FuelTransaction(transaction, fuel));
    }

    final transacWithKmBefore = await (_db.select(_db.transactions)
      ..where((t) => t.carId.equals(carId)
        & t.kilometers.isNotNull()
        & t.date.isSmallerThan(Constant(from)))
      ..orderBy([(t) => OrderingTerm.desc(t.date)])..limit(1)
      ).get();
    if (transacWithKmBefore.isNotEmpty) {
      final transaction = transacWithKmBefore.first;
      int insertIndex = transactions.indexWhere((t) => t.transaction.date.isBefore(transaction.date) || t.transaction.id == transaction.id);
      if (insertIndex == -1 || transactions[insertIndex].transaction.id != transaction.id) {
        if (insertIndex == -1) insertIndex = transactions.length;
        transactions.insert(insertIndex, RawTransaction(transaction));
      }
    }

    final transacWithKmAfter = await (_db.select(_db.transactions)
      ..where((t) => t.carId.equals(carId)
        & t.kilometers.isNotNull()
        & t.date.isBiggerThan(Constant(to)))
      ..orderBy([(t) => OrderingTerm.asc(t.date)])..limit(1)
      ).get();
    if (transacWithKmAfter.isNotEmpty) {
      final transaction = transacWithKmAfter.first;
      int insertIndex = transactions.length;
      while (insertIndex > 0 && (transactions[insertIndex - 1].transaction.date.isAfter(transaction.date) || transactions[insertIndex - 1].transaction.id == transaction.id)) {
        insertIndex--;
      }
      if (transactions[insertIndex].transaction.id != transaction.id) {
        transactions.insert(insertIndex, RawTransaction(transaction));
      }
    }

    
    
    return transactions;
  }

  Future<List<FuelTransaction>> getCarFuelHistory(int carId) async {
    final r = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])..where(_db.transactions.carId.equals(carId))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.kilometers)])).get();

    return r.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))).toList();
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

  Future<List<MaintenanceTransaction>> getCarMaintenanceHistory(int carId, String? type) async {
    final r = await (_db.select(_db.maintenances).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.maintenances.transactionId))
    ])..where(_db.transactions.carId.equals(carId) & (type == null ? Constant(true) : _db.maintenances.type.equals(type)))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.kilometers)])).get();

    return r.map((row) => MaintenanceTransaction(row.readTable(_db.transactions), row.readTable(_db.maintenances))).toList();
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

}