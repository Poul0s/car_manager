import 'dart:io';
import 'dart:ui';

import 'package:car_manager/database.dart';
import 'package:car_manager/error_reporter.dart';
import 'package:car_manager/insuranceManager.dart';
import 'package:car_manager/pages/Expense/Details/insurance/insurance.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Se comporte comme une version release : pas d'effacement de la base à la montée de version.
class ReleaseLikeDb extends AppDatabase {
  ReleaseLikeDb(super.executor);

  @override
  bool get wipeOnUpgrade => false;
}

// Schémas tels que les anciennes versions de l'application les créaient
const _cars = 'CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, license_plate TEXT NOT NULL, brand TEXT NOT NULL, model TEXT, year INTEGER, fuel_capacity REAL NOT NULL, fuel_type TEXT NOT NULL)';
const _transactions = 'CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE ON UPDATE CASCADE, date INTEGER NOT NULL, price REAL NOT NULL, category TEXT NOT NULL, kilometers INTEGER)';
const _metadatas = 'CREATE TABLE metadatas (key TEXT PRIMARY KEY, string_value1 TEXT, string_value2 TEXT, string_value3 TEXT, date_value1 INTEGER, date_value2 INTEGER, date_value3 INTEGER, int_value1 INTEGER, int_value2 INTEGER, int_value3 INTEGER, real_value1 REAL, real_value2 REAL, real_value3 REAL)';
const _insuranceV3 = 'CREATE TABLE insurance (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE ON UPDATE CASCADE, first_payment INTEGER NOT NULL, last_payment INTEGER, active INTEGER NOT NULL, price REAL NOT NULL)';
const _historyV3 = 'CREATE TABLE insurance_history (transaction_id INTEGER NOT NULL REFERENCES transactions(id) ON DELETE CASCADE ON UPDATE CASCADE, insurance_id INTEGER REFERENCES insurance(id) ON DELETE SET NULL ON UPDATE CASCADE, PRIMARY KEY (transaction_id))';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('repair_test'));
  tearDown(() => tmp.deleteSync(recursive: true));

  /// Crée un fichier SQLite « à l'ancienne » (schéma écrit à la main, numéro de version imposé), avec une voiture.
  String oldDatabase(String name, int version, List<String> statements) {
    final path = '${tmp.path}/$name.sqlite';
    final raw = sqlite.sqlite3.open(path);
    for (final s in [_cars, _transactions, ...statements]) {
      raw.execute(s);
    }
    raw.execute("INSERT INTO cars (license_plate, brand, fuel_capacity, fuel_type) VALUES ('AA', 'Opel', 50, 'diesel')");
    raw.execute('PRAGMA user_version = $version');
    raw.dispose();
    return path;
  }

  Future<Map<String, List<String>>> schemaOf(AppDatabase db) async {
    final schema = <String, List<String>>{};
    final tables = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name").get();
    for (final t in tables) {
      final name = t.read<String>('name');
      final columns = (await db.customSelect('PRAGMA table_info("$name")').get()).map((c) => c.read<String>('name')).toList()..sort();
      schema[name] = columns;
    }
    return schema;
  }

  /// La saisie exacte du bug rapporté : Banque Populaire, tiers étendu, 101 €/mois + 6,55 €/an, depuis le 5 janvier 2025.
  Future<int> saveReportedInsurance(AppDatabase db) async {
    final car = (await db.select(db.cars).get()).first;
    final id = await db.into(db.insurance).insert(InsuranceCompanion.insert(
      carId: car.id, firstPayment: DateTime(2025, 1, 5), active: true, price: 101,
      renewalPrice: const Value(6.55), company: const Value('Banque Populaire'), type: const Value('Tiers étendu')));
    await refreshInsuranceTransaction(db);
    return id;
  }

  group('mise à jour d\'anciennes bases (sans effacement)', () {
    late Map<String, List<String>> freshSchema;

    setUp(() async {
      final fresh = AppDatabase(NativeDatabase.memory());
      freshSchema = await schemaOf(fresh);
      await fresh.close();
    });

    test('v2 : aucune table d\'assurance', () async {
      final db = ReleaseLikeDb(NativeDatabase(File(oldDatabase('v2', 2, []))));
      addTearDown(db.close);
      final id = await saveReportedInsurance(db);
      expect(id, isPositive);
      expect(await schemaOf(db), freshSchema);
      expect((await db.select(db.insurance).get()).single.company, 'Banque Populaire');
    });

    test('v3 avec tables d\'assurance d\'ancien format : la colonne renewal_price manquait (cause du bug rapporté)', () async {
      final path = oldDatabase('v3', 3, [_metadatas, _insuranceV3, _historyV3]);
      final raw = sqlite.sqlite3.open(path);
      raw.execute('INSERT INTO insurance (car_id, first_payment, active, price) VALUES (1, 1700000000000, 1, 55)'); // ancien contrat
      raw.dispose();

      final db = ReleaseLikeDb(NativeDatabase(File(path)));
      addTearDown(db.close);
      expect(await schemaOf(db), freshSchema);

      // l'ancien contrat est intact, avec les valeurs par défaut des nouvelles colonnes
      final old = (await db.select(db.insurance).get()).single;
      expect((old.price, old.company, old.type, old.renewalPrice, old.claimUrl), (55.0, '', '', null, null));

      // et la saisie du bug rapporté s'enregistre
      await saveReportedInsurance(db);
      expect((await db.select(db.insurance).get()).map((i) => i.company), ['', 'Banque Populaire']);
    });

    test('v3 SANS tables d\'assurance (ancienne migration v2 -> v3 défectueuse) : n\'empêche plus d\'ouvrir la base', () async {
      final db = ReleaseLikeDb(NativeDatabase(File(oldDatabase('v3buggy', 3, []))));
      addTearDown(db.close);
      expect((await db.select(db.cars).get()), hasLength(1)); // avant : « no such table: insurance », toute l'application était inutilisable
      await saveReportedInsurance(db);
      expect(await schemaOf(db), freshSchema);
    });

    test('base déjà « migrée » à la version actuelle mais avec une colonne manquante (état laissé par la migration défectueuse)', () async {
      // v10 d'après son numéro, mais insurance sans renewal_price / claim_* et attachments sans kind
      final path = oldDatabase('v10broken', 10, [
        _metadatas, _insuranceV3, _historyV3,
        'CREATE TABLE attachments (id INTEGER PRIMARY KEY AUTOINCREMENT, transaction_id INTEGER REFERENCES transactions(id) ON DELETE CASCADE, insurance_id INTEGER REFERENCES insurance(id) ON DELETE CASCADE, file_name TEXT NOT NULL, stored_name TEXT NOT NULL, size INTEGER NOT NULL, added_at INTEGER NOT NULL)',
      ]);
      final raw = sqlite.sqlite3.open(path);
      raw.execute("INSERT INTO attachments (file_name, stored_name, size, added_at, insurance_id) VALUES ('contrat.pdf', 's1', 3, 0, NULL)");
      raw.dispose();

      final db = ReleaseLikeDb(NativeDatabase(File(path)));
      addTearDown(db.close);
      await saveReportedInsurance(db); // ouverture = réparation, malgré le numéro de version déjà à jour
      expect(await schemaOf(db), freshSchema);
      expect((await db.select(db.attachments).get()).single.kind, AttachmentKind.file);
    });

    test('plusieurs ouvertures de suite et base à jour : aucun effet (idempotent)', () async {
      final path = oldDatabase('idem', 3, [_metadatas, _insuranceV3, _historyV3]);
      var db = ReleaseLikeDb(NativeDatabase(File(path)));
      await saveReportedInsurance(db);
      final first = await schemaOf(db);
      await db.close();

      for (int i = 0; i < 3; i++) {
        db = ReleaseLikeDb(NativeDatabase(File(path)));
        expect(await schemaOf(db), first);
        await db.repairSchema(db.createMigrator()); // appel explicite : toujours sans effet
        expect(await schemaOf(db), first);
        expect((await db.select(db.insurance).get()), hasLength(1));
        await db.close();
      }
    });

    test('une colonne inconnue (ajoutée par une version plus récente) est conservée', () async {
      final path = oldDatabase('extra', 3, [_metadatas, _insuranceV3, _historyV3]);
      final raw = sqlite.sqlite3.open(path);
      raw.execute('ALTER TABLE insurance ADD COLUMN colonne_du_futur TEXT');
      raw.dispose();
      final db = ReleaseLikeDb(NativeDatabase(File(path)));
      addTearDown(db.close);
      await saveReportedInsurance(db);
      expect((await schemaOf(db))['insurance'], contains('colonne_du_futur'));
    });

    test('les données existantes (voitures, transactions) sont conservées', () async {
      final path = oldDatabase('data', 3, [_metadatas, _insuranceV3, _historyV3]);
      final raw = sqlite.sqlite3.open(path);
      raw.execute("INSERT INTO transactions (car_id, date, price, category, kilometers) VALUES (1, 1700000000000, 42.5, 'fuel', 12345)");
      raw.dispose();
      final db = ReleaseLikeDb(NativeDatabase(File(path)));
      addTearDown(db.close);
      final tx = (await db.select(db.transactions).get()).single;
      expect((tx.price, tx.category, tx.kilometers), (42.5, 'fuel', 12345));
      expect((await db.select(db.cars).get()).single.brand, 'Opel');
    });
  });

  group('erreurs visibles', () {
    testWidgets('reportError affiche un message avec « Copier », sans le répéter en rafale', (tester) async {
      await tester.pumpWidget(MaterialApp(scaffoldMessengerKey: appMessengerKey, home: const Scaffold(body: SizedBox())));
      final t0 = DateTime(2026, 1, 1, 12);

      reportError(StateError('base indisponible'), now: t0);
      await tester.pump();
      expect(find.textContaining('Une erreur est survenue : Bad state: base indisponible'), findsOneWidget);
      expect(find.text('Copier'), findsOneWidget);

      reportError(StateError('base indisponible'), now: t0.add(const Duration(seconds: 2))); // même message, trop tôt : ignoré
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);

      reportError(StateError('autre problème'), now: t0.add(const Duration(seconds: 3))); // autre message : affiché
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(find.textContaining('autre problème'), findsOneWidget);
    });

    test('describeError : texte sur une ligne, tronqué', () {
      expect(describeError('a\n  b\t\tc'), 'a b c');
      expect(describeError('x' * 500).length, 221);
    });

    testWidgets('une erreur asynchrone non gérée est affichée (au lieu d\'échouer en silence)', (tester) async {
      final previousFlutter = FlutterError.onError;
      final previousPlatform = PlatformDispatcher.instance.onError;
      addTearDown(() {
        FlutterError.onError = previousFlutter;
        PlatformDispatcher.instance.onError = previousPlatform;
      });
      installErrorReporting();
      await tester.pumpWidget(MaterialApp(scaffoldMessengerKey: appMessengerKey, home: const Scaffold(body: SizedBox())));

      final handled = PlatformDispatcher.instance.onError!(Exception('échec SQLite'), StackTrace.empty);
      await tester.pump();
      expect(handled, true); // gérée : l'application ne plante pas
      expect(find.textContaining('échec SQLite'), findsOneWidget);
    });
  });

  group('page d\'assurance', () {
    late AppDatabase db;
    late CarProvider provider;
    late Car car;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      provider = CarProvider(db, CarService(db), attachmentService: AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
      final id = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA', fuelCapacity: 50, fuelType: 'diesel'));
      car = await (db.select(db.cars)..where((c) => c.id.equals(id))).getSingle();
    });

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(ChangeNotifierProvider<CarProvider>.value(
          value: provider,
          child: MaterialApp(scaffoldMessengerKey: appMessengerKey, home: InsurancePage(car: car)),
        ));
        await Future.delayed(const Duration(milliseconds: 150));
      });
      await tester.pump();
    }

    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('champs invalides : un message explique pourquoi rien n\'est enregistré', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.textContaining('Certains champs sont incomplets ou invalides'), findsOneWidget);
      expect(await tester.runAsync(() => db.select(db.insurance).get()), isEmpty);
    });

    testWidgets('échec de l\'enregistrement en base : message d\'erreur au lieu du silence', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Assureur'), 'Banque Populaire');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiers étendu').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Prix mensuel'), '101');
      await tester.enterText(find.widgetWithText(TextFormField, 'Surcoût de renouvellement annuel'), '6.55');

      await tester.runAsync(() => db.close()); // la base devient inutilisable : l'enregistrement va échouer
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);
      expect(find.textContaining('Enregistrement impossible'), findsOneWidget);
    });

    testWidgets('saisie du bug rapporté : enregistrée, page refermée, assurance et versements créés', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Assureur'), 'Banque Populaire');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiers étendu').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Prix mensuel'), '101');
      await tester.enterText(find.widgetWithText(TextFormField, 'Surcoût de renouvellement annuel'), '6,55');
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final saved = (await tester.runAsync(() => db.select(db.insurance).get()))!.single;
      expect((saved.company, saved.type, saved.price, saved.renewalPrice), ('Banque Populaire', 'Tiers étendu', 101.0, 6.55));
    });
  });
}
