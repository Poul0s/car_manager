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
      case 'repair':
        return RepairTransaction.fromJson(json);
      case 'carpooling':
        return CarpoolTransaction.fromJson(json);
      case 'fuel_allowance':
        return FuelAllowanceTransaction.fromJson(json);
      case 'bonus':
        return BonusTransaction.fromJson(json);
      default:
        return RawTransaction.fromJson(json);
    }
  }
}

class FuelHistory extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  RealColumn get fuelAmount => real()();
  BoolColumn get tankFull => boolean()();
  /// Plein ajouté par la régularisation (plein oublié, quantité estimée d'après la consommation moyenne d'avant) et non saisi à la main.
  BoolColumn get generated => boolean().withDefault(const Constant(false))();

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
    // un export antérieur à la régularisation n'a pas la clé `generated` : ce sont des pleins saisis à la main
    final fuel = {'generated': false, ...(json['fuel'] as Map<String, dynamic>)};
    return FuelTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      FuelHistoryData.fromJson(fuel),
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
  // Comment déclarer un sinistre (constat) : chaque moyen est optionnel, le PDF du constat
  // est une pièce jointe de l'assurance de type AttachmentKind.claim
  TextColumn get claimUrl => text().nullable()();
  TextColumn get claimNote => text().nullable()();
  TextColumn get claimAppPackage => text().nullable()();
  TextColumn get claimAppName => text().nullable()();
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


/// Réparation suite à un accident : description détaillée et, si besoin, une ligne par poste de réparation.
/// Le prix de la transaction est le montant réellement payé (somme des lignes payées s'il y en a,
/// sinon le total saisi à la main).
class Repairs extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get title => text().withLength(max: 64)();
  TextColumn get description => text().withDefault(const Constant(''))();
  BoolColumn get hasQuote => boolean().withDefault(const Constant(false))(); // un devis existe : les lignes peuvent être « à payer »

  @override
  Set<Column> get primaryKey => {transactionId};
}

class RepairItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get label => text().withLength(max: 128)();
  RealColumn get price => real()();
  BoolColumn get paid => boolean().withDefault(const Constant(true))();
}

class RepairTransaction extends TransactionWithDetails {
  final Repair repair;
  const RepairTransaction(super.transaction, this.repair);

  @override Map<String, dynamic> toJson() => {
    'type': 'repair',
    'transaction': transaction.toJson(),
    'repair': repair.toJson(),
  };

  factory RepairTransaction.fromJson(Map<String, dynamic> json) {
    return RepairTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      Repair.fromJson(json['repair'] as Map<String, dynamic>),
    );
  }
}

/// Covoiturage (un gain) : trajet effectué avec des passagers. Le prix de la transaction est le gain total
/// de la journée pour ce trajet, la date de la transaction est le jour du trajet.
class Carpoolings extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  RealColumn get distanceKm => real()(); // kilomètres parcourus pendant le trajet (pas le compteur du véhicule)
  IntColumn get passengers => integer()(); // passagers récupérés
  TextColumn get departure => text().withLength(max: 64)();
  TextColumn get arrival => text().withLength(max: 64)();

  @override
  Set<Column> get primaryKey => {transactionId};
}

class CarpoolTransaction extends TransactionWithDetails {
  final Carpooling carpool;
  const CarpoolTransaction(super.transaction, this.carpool);

  @override Map<String, dynamic> toJson() => {
    'type': 'carpooling',
    'transaction': transaction.toJson(),
    'carpool': carpool.toJson(),
  };

  factory CarpoolTransaction.fromJson(Map<String, dynamic> json) {
    return CarpoolTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      Carpooling.fromJson(json['carpool'] as Map<String, dynamic>),
    );
  }
}

/// Prime essence : somme versée chaque mois par l'employeur pour le carburant (un gain).
/// Les versements sont générés automatiquement, un par mois, entre [firstPayment] et [lastPayment].
class FuelAllowances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get carId => integer().references(Cars, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get label => text().withLength(max: 32).withDefault(const Constant(''))(); // employeur / intitulé
  RealColumn get amount => real()(); // montant mensuel appliqué aux PROCHAINS versements générés
  DateTimeColumn get firstPayment => dateTime()(); // premier versement ; son jour du mois est celui de tous les suivants
  DateTimeColumn get lastPayment => dateTime().nullable()(); // dernier versement possible (inclus) ; null = pas de fin
}

/// Lien entre un versement généré (transaction) et sa prime.
class FuelAllowanceHistory extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  IntColumn get allowanceId => integer().references(FuelAllowances, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  RealColumn get expectedAmount => real()(); // montant prévu à la génération : diffère du prix si le versement a été modifié à la main

  @override
  Set<Column> get primaryKey => {transactionId};
}

class FuelAllowanceTransaction extends TransactionWithDetails {
  final FuelAllowanceHistoryData allowance;
  const FuelAllowanceTransaction(super.transaction, this.allowance);

  /// Versement modifié à la main (son montant n'est plus celui prévu).
  bool get isAdjusted => (transaction.price - allowance.expectedAmount).abs() > 0.005;

  @override Map<String, dynamic> toJson() => {
    'type': 'fuel_allowance',
    'transaction': transaction.toJson(),
    'allowance': allowance.toJson(),
  };

  factory FuelAllowanceTransaction.fromJson(Map<String, dynamic> json) {
    return FuelAllowanceTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      FuelAllowanceHistoryData.fromJson(json['allowance'] as Map<String, dynamic>),
    );
  }
}

/// Bonus : n'importe quel gain ponctuel (prime, remboursement, vente...), décrit librement.
/// Le prix de la transaction est le montant gagné, sa date le jour du gain.
@DataClassName('BonusData')
class Bonuses extends Table {
  IntColumn get transactionId => integer().references(Transactions, #id, onDelete: KeyAction.cascade, onUpdate: KeyAction.cascade)();
  TextColumn get title => text().withLength(max: 64)();
  TextColumn get description => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {transactionId};
}

class BonusTransaction extends TransactionWithDetails {
  final BonusData bonus;
  const BonusTransaction(super.transaction, this.bonus);

  @override Map<String, dynamic> toJson() => {
    'type': 'bonus',
    'transaction': transaction.toJson(),
    'bonus': bonus.toJson(),
  };

  factory BonusTransaction.fromJson(Map<String, dynamic> json) {
    return BonusTransaction(
      Transaction.fromJson(json['transaction'] as Map<String, dynamic>),
      BonusData.fromJson(json['bonus'] as Map<String, dynamic>),
    );
  }
}

/// Rôle d'une pièce jointe : fichier quelconque, photo (accident...) ou constat PDF d'une assurance.
class AttachmentKind {
  static const String file = 'file';
  static const String photo = 'photo';
  static const String claim = 'claim';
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
  TextColumn get kind => text().withDefault(const Constant(AttachmentKind.file))(); // voir AttachmentKind
  IntColumn get size => integer()(); // en octets
  DateTimeColumn get addedAt => dateTime()();
}

@DriftDatabase(tables: [Cars, Transactions, FuelHistory, Maintenances, Metadatas, Insurance, InsuranceHistory, Attachments, Repairs, RepairItems, Carpoolings, FuelAllowances, FuelAllowanceHistory, Bonuses])
class AppDatabase extends _$AppDatabase {

  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());
  
  @override
  int get schemaVersion => 11;

  /// En debug, une montée de version efface toutes les tables (pratique en développement).
  /// Surchargé à false dans les tests de migration.
  @visibleForTesting
  bool get wipeOnUpgrade => kDebugMode;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // SQLite n'applique les clés étrangères (cascade / set null) que si on l'active à chaque ouverture
      await customStatement('PRAGMA foreign_keys = ON');
      // Filet de sécurité : une base déjà « migrée » par une version défectueuse (colonne ou table manquante) est réparée
      // dès l'ouverture, sans attendre une future version du schéma.
      if (!details.wasCreated && !wipeOnUpgrade) {
        await repairSchema(createMigrator());
      }
    },
    onUpgrade: (m, from, to) async {
      if (wipeOnUpgrade) {
        // delete all tables and recreate them on debug mode
        await customStatement('DROP TABLE IF EXISTS bonuses');
        await customStatement('DROP TABLE IF EXISTS fuel_allowance_history');
        await customStatement('DROP TABLE IF EXISTS fuel_allowances');
        await customStatement('DROP TABLE IF EXISTS carpoolings');
        await customStatement('DROP TABLE IF EXISTS repair_items');
        await customStatement('DROP TABLE IF EXISTS repairs');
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

      // Une seule opération, valable quelle que soit la version de départ : on compare la base au schéma actuel.
      // (Des étapes « de la version X à Y » ont déjà oublié des cas : une base v3 n'a jamais reçu la colonne renewal_price,
      // et une base marquée v3 sans tables d'assurance faisait échouer toute la migration.)
      await repairSchema(m);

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

  /// Met la base au schéma actuel, sans rien supprimer : crée les tables absentes et ajoute les colonnes absentes.
  /// Idempotente (sans effet sur une base à jour) et indépendante de la version de départ.
  /// Les colonnes ajoutées après coup sont nullables ou ont une valeur par défaut, comme SQLite l'exige.
  @visibleForTesting
  Future<void> repairSchema(Migrator m) async {
    final existing = <String, Set<String>>{};
    final tables = await customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'").get();
    for (final row in tables) {
      final name = row.read<String>('name');
      final columns = await customSelect('PRAGMA table_info("$name")').get();
      existing[name] = columns.map((c) => c.read<String>('name')).toSet();
    }

    for (final table in allTables) {
      final columns = existing[table.actualTableName];
      try {
        if (columns == null) {
          await m.createTable(table);
        } else {
          for (final column in table.$columns) {
            if (!columns.contains(column.name)) await m.addColumn(table, column);
          }
        }
      } catch (e) {
        // une table ne doit pas empêcher de réparer les autres ni d'ouvrir l'application
        if (kDebugMode) print('repairSchema(${table.actualTableName}) : $e');
      }
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_database',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationDocumentsDirectory,
      ),
    );
  }
}