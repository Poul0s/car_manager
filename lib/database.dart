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

  
  Map<String, dynamic> toJson() => {
    'type': null,
    'transaction': transaction.toJson(),
  };

  factory TransactionWithDetails.fromJson(Map<String, dynamic> json) {
    // ... complete transaction
    switch (json['type']) {
      case 'fuel':
        return FuelTransaction.fromJson(json);
      case 'maintenance':
        return MaintenanceTransaction.fromJson(json);
      case 'insurance':
        return InsuranceTransaction.fromJson(json);
      default:
        return RawTransaction.fromJson(json);
    }
  }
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

  @override Map<String, dynamic> toJson() => {
    'type': 'fuel',
    'transaction': transaction.toJson(),
    'fuel': fuel.toJson(),
  };

  factory FuelTransaction.fromJson(Map<String, dynamic> json) {
    return FuelTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      FuelHistoryData.fromJson(json['fuel'] as Map<String, dynamic>),
    );
  }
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

  @override Map<String, dynamic> toJson() => {
    'type': 'maintenance',
    'transaction': transaction.toJson(),
    'maintenance': maintenance.toJson(),
  };

  factory MaintenanceTransaction.fromJson(Map<String, dynamic> json) {
    return MaintenanceTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      Maintenance.fromJson(json['maintenance'] as Map<String, dynamic>),
    );
  }
}



// Cas fallback (type inconnu ou sans détails)
class RawTransaction extends TransactionWithDetails {
  const RawTransaction(super.transaction);

    @override Map<String, dynamic> toJson() => {
      'type': 'raw',
      'transaction': transaction.toJson(),
    };

  factory RawTransaction.fromJson(Map<String, dynamic> json) {
    return RawTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
    );
  }
}


class Metadatas extends Table {
  TextColumn get key => text()();
  TextColumn get stringValue1 => text().nullable()();
  TextColumn get stringValue2 => text().nullable()();
  TextColumn get stringValue3 => text().nullable()();
  DateTimeColumn get dateValue1 => dateTime().nullable()();
  DateTimeColumn get dateValue2 => dateTime().nullable()();
  DateTimeColumn get dateValue3 => dateTime().nullable()();
  IntColumn get intValue1 => integer().nullable()();
  IntColumn get intValue2 => integer().nullable()();
  IntColumn get intValue3 => integer().nullable()();
  RealColumn get realValue1 => real().nullable()();
  RealColumn get realValue2 => real().nullable()();
  RealColumn get realValue3 => real().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

// todo creer classe insurance avec tt data de rep
class Insurance extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get carId => integer().references(Cars, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  DateTimeColumn get firstPayment => dateTime()();
  DateTimeColumn get lastPayment => dateTime().nullable()();
  BoolColumn get active => boolean()();
  RealColumn get price => real()();
  RealColumn get renewalPrice => real().nullable()();
  TextColumn get company => text().withLength(max: 32).withDefault(const Constant(''))();
  TextColumn get type => text().withLength(max: 32).withDefault(const Constant(''))();
}

class InsuranceHistory extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  IntColumn get insuranceId => integer().nullable().references(Insurance, #id, onDelete: KeyAction.setNull, onUpdate: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {transactionId};
}

class InsuranceTransaction extends TransactionWithDetails {
  final InsuranceHistoryData insurance;
  const InsuranceTransaction(super.transaction, this.insurance);

  @override Map<String, dynamic> toJson() => {
    'type': 'insurance',
    'transaction': transaction.toJson(),
    'insurance': insurance.toJson(),
  };

  factory InsuranceTransaction.fromJson(Map<String, dynamic> json) {
    return InsuranceTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      InsuranceHistoryData.fromJson(json['insurance'] as Map<String, dynamic>),
    );
  }
}


/// Pièce jointe (PDF, image, ...) rattachée soit à une transaction (plein, entretien, ...),
/// soit à un contrat d'assurance. Le fichier lui-même est stocké dans le dossier `attachments/`
/// de l'application, sous le nom [storedName].
class Attachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().nullable().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  IntColumn get insuranceId => integer().nullable().references(Insurance, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get fileName => text()(); // nom d'origine affiché à l'utilisateur
  TextColumn get storedName => text()(); // nom du fichier dans le dossier de stockage
  IntColumn get size => integer()(); // en octets
  DateTimeColumn get addedAt => dateTime()();
}

@DriftDatabase(tables: [Cars, Transactions, FuelHistory, Maintenances, Metadatas, Insurance, InsuranceHistory, Attachments])
class AppDatabase extends _$AppDatabase {

  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());
  
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // SQLite n'applique les clés étrangères (cascade / set null) que si on l'active à chaque ouverture
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onUpgrade: (m, from, to) async {
      if (kDebugMode) {
        // delete all tables and recreate them on debug mode
        await customStatement('DROP TABLE IF EXISTS attachments');
        await customStatement('DROP TABLE IF EXISTS insurance');
        await customStatement('DROP TABLE IF EXISTS insurance_history');
        await customStatement('DROP TABLE IF EXISTS fuel_history');
        await customStatement('DROP TABLE IF EXISTS maintenances');
        await customStatement('DROP TABLE IF EXISTS transactions');
        await customStatement('DROP TABLE IF EXISTS cars');
        await customStatement('DROP TABLE IF EXISTS metadatas');
        await m.createAll();
        return;
      }

      if (from < 3 && to >= 3) {
        await m.createTable(metadatas);
        await m.createTable(insurance);
        await m.createTable(insuranceHistory);
      }
      if (from >= 3 && from < 4 && to >= 4) {
        await m.addColumn(insurance, insurance.company);
        await m.addColumn(insurance, insurance.type);
      }
      if (from >= 4 && from < 5 && to >= 5) {
        await m.addColumn(insurance, insurance.renewalPrice);
      }
      if (from < 6 && to >= 6) {
        await m.createTable(attachments);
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