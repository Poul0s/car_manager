import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class Cars extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get licensePlate => text().withLength(max: 32)();
  TextColumn get brand => text().withLength(max: 32)();
  TextColumn get model => text().withLength(max: 32).nullable()();
  IntColumn get year => integer().nullable()();
  RealColumn get fuelCapacity => real()();
  TextColumn get fuelType => text().withLength(max: 32)();
}

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get carId => integer().references(Cars, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  RealColumn get price => real()();
  TextColumn get category => text().withLength(max: 32)();
  IntColumn get kilometers => integer().nullable()();
}
class TransactionWithDetails {
  final Transaction transaction;
  const TransactionWithDetails(this.transaction);
}

class FuelHistory extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  RealColumn get fuelAmount => real()();
  BoolColumn get tankFull => boolean()();

  @override
  Set<Column> get primaryKey => {transactionId};
}
class FuelTransaction extends TransactionWithDetails {
  final FuelHistoryData fuel;
  const FuelTransaction(super.transaction, this.fuel);
}

class Maintenances extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get type => text()();
  DateTimeColumn get nextReminderDate => dateTime().nullable()();
  IntColumn get nextReminderMileage => integer().nullable()();

  @override
  Set<Column> get primaryKey => {transactionId};
}
class MaintenanceTransaction extends TransactionWithDetails {
  final Maintenance maintenance;
  const MaintenanceTransaction(super.transaction, this.maintenance);
}



// Cas fallback (type inconnu ou sans détails)
class RawTransaction extends TransactionWithDetails {
  const RawTransaction(super.transaction);
}



@DriftDatabase(tables: [Cars, Transactions, FuelHistory, Maintenances])
class AppDatabase extends _$AppDatabase {

  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());
  
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (kDebugMode) {
        // delete all tables and recreate them on debug mode
        await customStatement('DROP TABLE IF EXISTS fuel_history');
        await customStatement('DROP TABLE IF EXISTS maintenances');
        await customStatement('DROP TABLE IF EXISTS transactions');
        await customStatement('DROP TABLE IF EXISTS cars');
        await m.createAll();
        return;
      }

      // DO NOT DELETE
      // if (from < 0) {
        /// ajout d'une table :
        // await m.createTable(cars);

        /// ajout d'une colonne :
        // await m.addColumn(fuelHistoryTable, fuelHistoryTable.fullTank);

        /// modification d'une colonne (ex: rendre nullable) :
        // customStatemenmt('...');
      // }

    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_database',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationDocumentsDirectory,
      ),
    );
  }
}