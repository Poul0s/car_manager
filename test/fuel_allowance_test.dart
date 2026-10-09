import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'package:car_manager/database.dart';
import 'package:car_manager/fuelAllowanceManager.dart';
import 'package:car_manager/monthlySchedule.dart';
import 'package:car_manager/pages/Expense/Details/fuelAllowance/fuelAllowance.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Base de test qui applique vraiment les migrations (en debug, la vraie base efface tout à la montée de version).
class _MigrationDb extends AppDatabase {
  _MigrationDb(super.executor);

  @override
  bool get wipeOnUpgrade => false;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late AppDatabase db;
  late CarProvider provider;
  late int carId;

  Future<int> addAllowance({required DateTime first, DateTime? last, double amount = 100, String label = 'Acme'}) {
    return db.into(db.fuelAllowances).insert(FuelAllowancesCompanion.insert(
      carId: carId, firstPayment: first, amount: amount, label: Value(label), lastPayment: Value(last)));
  }

  Future<List<FuelAllowanceTransaction>> payments(int allowanceId) => provider.reader.getFuelAllowanceHistory(allowanceId);

  String day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  Future<List<String>> dates(int allowanceId) async => (await payments(allowanceId)).reversed.map((t) => day(t.transaction.date)).toList();

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('allowance_test');
    db = AppDatabase(NativeDatabase.memory());
    provider = CarProvider(db, CarService(db), attachmentService: AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  group('calendrier mensuel', () {
    test('même jour chaque mois, fin de mois ramenée au dernier jour sans décalage durable', () {
      var d = DateTime(2025, 1, 31);
      final seen = <String>[];
      for (int i = 0; i < 5; i++) {
        seen.add(day(d));
        d = nextMonthlyDate(d, 31);
      }
      expect(seen, ['2025-01-31', '2025-02-28', '2025-03-31', '2025-04-30', '2025-05-31']);
      expect(day(nextMonthlyDate(DateTime(2024, 1, 31), 31)), '2024-02-29'); // année bissextile
      expect(day(nextMonthlyDate(DateTime(2025, 12, 5), 5)), '2026-01-05'); // changement d'année
    });
  });

  group('génération des versements', () {
    test('un versement par mois jusqu\'à aujourd\'hui, au montant de la prime, sans doublon', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), amount: 120);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 4, 10));
      expect(await dates(id), ['2026-01-05', '2026-02-05', '2026-03-05', '2026-04-05']);

      final first = (await payments(id)).last;
      expect((first.transaction.price, first.transaction.category, first.allowance.expectedAmount, first.isAdjusted), (120.0, 'fuel_allowance', 120.0, false));
      expect(first.transaction.kilometers, isNull);

      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 4, 10)); // 2e passage
      expect(await payments(id), hasLength(4));
      expect(await db.select(db.transactions).get(), hasLength(4));
    });

    test('jour de versement : inclus le jour même, pas la veille', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 15));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 14));
      expect(await dates(id), ['2026-01-15']);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 15, 8));
      expect(await dates(id), ['2026-01-15', '2026-02-15']);
    });

    test('dernier versement inclus ; prime terminée : plus rien après', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), last: DateTime(2026, 3, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 9, 1));
      expect(await dates(id), ['2026-01-05', '2026-02-05', '2026-03-05']);
    });

    test('prime pas encore commencée : rien de généré', () async {
      final id = await addAllowance(first: DateTime(2026, 6, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 4, 10));
      expect(await payments(id), isEmpty);
    });

    test('versement le 31 : fin de mois respectée', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 31));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 4, 30));
      expect(await dates(id), ['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30']);
    });

    test('plusieurs primes et plusieurs voitures : chacune génère les siens', () async {
      final other = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'B', licensePlate: 'BB', fuelCapacity: 40, fuelType: 'essence'));
      final a = await addAllowance(first: DateTime(2026, 1, 5), amount: 50);
      final b = await db.into(db.fuelAllowances).insert(FuelAllowancesCompanion.insert(carId: other, firstPayment: DateTime(2026, 2, 10), amount: 70));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 20));
      expect(await payments(a), hasLength(3));
      expect(await payments(b), hasLength(2));
      expect((await payments(b)).every((t) => t.transaction.carId == other), true);
    });

    test('un versement existant dont la date a bougé de quelques jours n\'est pas dupliqué', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      final feb = (await payments(id))[1];
      await (db.update(db.transactions)..where((t) => t.id.equals(feb.transaction.id))).write(TransactionsCompanion(date: Value(DateTime(2026, 2, 7))));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      expect(await payments(id), hasLength(3));
    });

    test('vérification quotidienne : une seule fois par jour, le lendemain on rattrape', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await checkForFuelAllowanceRefresh(db, now: DateTime(2026, 1, 10));
      expect(await payments(id), hasLength(1));

      final late = await addAllowance(first: DateTime(2026, 1, 8)); // ajoutée sans passer par le fournisseur (pas de rafraîchissement)
      await checkForFuelAllowanceRefresh(db, now: DateTime(2026, 1, 10, 18)); // même jour : rien
      expect(await payments(late), isEmpty);
      await checkForFuelAllowanceRefresh(db, now: DateTime(2026, 1, 11));
      expect(await payments(late), hasLength(1));
    });
  });

  group('modifications manuelles', () {
    test('un versement modifié à la main est marqué ajusté, conservé et jamais régénéré (même à 0)', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), amount: 100);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      final feb = (await payments(id))[1];

      await provider.updateFuelAllowanceTransaction(feb.transaction.id, 0);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));

      final after = await payments(id);
      expect(after, hasLength(3));
      final febAfter = after.firstWhere((t) => t.transaction.id == feb.transaction.id);
      expect((febAfter.transaction.price, febAfter.isAdjusted, febAfter.allowance.expectedAmount), (0.0, true, 100.0));
      expect(after.where((t) => t.isAdjusted), hasLength(1));
    });

    test('changer le montant ne touche que les prochains versements', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), amount: 100);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));

      // changement du montant mensuel (au niveau base : le fournisseur régénère jusqu'à la vraie date du jour)
      await (db.update(db.fuelAllowances)..where((a) => a.id.equals(id))).write(const FuelAllowancesCompanion(amount: Value(120)));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 5, 10));

      final all = (await payments(id)).reversed.toList();
      expect(all.map((t) => t.transaction.price), [100.0, 100.0, 100.0, 120.0, 120.0]);
      expect(all.map((t) => t.allowance.expectedAmount), [100.0, 100.0, 100.0, 120.0, 120.0]);
      expect(all.where((t) => t.isAdjusted), isEmpty); // un changement de montant n'« ajuste » pas l'historique
    });

    test('modifier un versement avec « appliquer aux prochains » change aussi le montant de la prime', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), amount: 100);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 10));
      final feb = (await payments(id)).first;

      await provider.updateFuelAllowanceTransaction(feb.transaction.id, 150, applyToFuture: true);
      expect((await provider.reader.getCarFuelAllowances(carId)).single.amount, 150);

      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      expect((await payments(id)).first.transaction.price, 150); // mars au nouveau montant
      expect((await payments(id)).last.transaction.price, 100); // janvier inchangé

      // sans la case : le montant de la prime ne bouge pas
      await provider.updateFuelAllowanceTransaction(feb.transaction.id, 90);
      expect((await provider.reader.getCarFuelAllowances(carId)).single.amount, 150);
    });
  });

  group('arrêt et reprise', () {
    test('arrêt aujourd\'hui : rien de plus n\'est généré', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 10));
      await provider.stopFuelAllowance(id, DateTime(2026, 2, 10));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 8, 1));
      expect(await dates(id), ['2026-01-05', '2026-02-05']);
      expect((await provider.reader.getCarFuelAllowances(carId)).single.lastPayment, DateTime(2026, 2, 10));
    });

    test('arrêt à une date passée : versements suivants conservés ou supprimés au choix', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 5, 10)); // jan à mai

      expect(await provider.stopFuelAllowance(id, DateTime(2026, 2, 20)), 0);
      expect(await payments(id), hasLength(5)); // conservés

      expect(await provider.stopFuelAllowance(id, DateTime(2026, 2, 20), deleteLaterPayments: true), 3);
      expect(await dates(id), ['2026-01-05', '2026-02-05']);
      expect(await db.select(db.transactions).get(), hasLength(2)); // les transactions elles-mêmes sont supprimées
    });

    test('le versement du jour d\'arrêt est conservé (dernier versement inclus)', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      expect(await provider.stopFuelAllowance(id, DateTime(2026, 2, 5), deleteLaterPayments: true), 1); // seul mars part
      expect(await dates(id), ['2026-01-05', '2026-02-05']);
    });

    test('reprise : date de fin supprimée, versements manquants rattrapés', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 10));
      await provider.stopFuelAllowance(id, DateTime(2026, 2, 10));
      await provider.resumeFuelAllowance(id); // « maintenant » réel : versements jusqu'à aujourd'hui
      final allowance = (await provider.reader.getCarFuelAllowances(carId)).single;
      expect(allowance.lastPayment, isNull);
      expect((await payments(id)).length, greaterThan(2));
    });

    test('statut : à venir, en cours, terminée', () {
      FuelAllowance a(DateTime first, [DateTime? last]) => FuelAllowance(id: 1, carId: 1, label: '', amount: 1, firstPayment: first, lastPayment: last);
      final now = DateTime(2026, 6, 15);
      expect(fuelAllowanceStatus(a(DateTime(2026, 7, 1)), now), FuelAllowanceStatus.upcoming);
      expect(fuelAllowanceStatus(a(DateTime(2026, 1, 1)), now), FuelAllowanceStatus.active);
      expect(fuelAllowanceStatus(a(DateTime(2026, 1, 1), DateTime(2026, 6, 15)), now), FuelAllowanceStatus.active); // dernier jour : encore en cours
      expect(fuelAllowanceStatus(a(DateTime(2026, 1, 1), DateTime(2026, 6, 14)), now), FuelAllowanceStatus.ended);
      expect(fuelAllowanceStatus(a(DateTime(2026, 6, 15)), now), FuelAllowanceStatus.active);
    });
  });

  group('suppression et données', () {
    test('supprimer la prime supprime ses versements ; les autres transactions restent', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5));
      await db.into(db.transactions).insert(TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2026, 1, 1)), price: const Value(50), category: const Value('fuel')));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      await provider.deleteFuelAllowance(id);
      expect(await db.select(db.fuelAllowances).get(), isEmpty);
      expect(await db.select(db.fuelAllowanceHistory).get(), isEmpty);
      expect((await db.select(db.transactions).get()).map((t) => t.category), ['fuel']);
    });

    test('supprimer la voiture supprime primes et versements (cascade)', () async {
      await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      await provider.deleteCar(carId);
      expect(await db.select(db.fuelAllowances).get(), isEmpty);
      expect(await db.select(db.fuelAllowanceHistory).get(), isEmpty);
      expect(await db.select(db.transactions).get(), isEmpty);
    });

    test('les versements sont des gains (statistiques), avec leur montant réel', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), amount: 100);
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      await provider.updateFuelAllowanceTransaction((await payments(id))[1].transaction.id, 60);
      final financial = calculateFinancialSummarySync(
        await provider.reader.getCarTransactions(carId, dateAsc: true), DateTime(2026, 1, 1), DateTime(2026, 3, 31));
      expect(financial.totalGains, 260);
      expect(financial.gainByCategory['fuel_allowance'], 260);
      expect(financial.totalExpenses, 0);
    });

    test('relues comme FuelAllowanceTransaction dans la liste de toutes les transactions', () async {
      await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 10));
      expect((await provider.reader.getCarTransactions(carId)).whereType<FuelAllowanceTransaction>(), hasLength(2));
    });
  });

  group('export / import / restauration', () {
    late AppDatabase db2;
    late ExportService exporter;
    late ExportService importer;

    setUp(() {
      db2 = AppDatabase(NativeDatabase.memory());
      exporter = ExportService(db, CarService(db), AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
      importer = ExportService(db2, CarService(db2), AttachmentService(db2, baseDir: Directory('${tmp.path}/store2')));
    });
    tearDown(() => db2.close());

    test('aller-retour : prime, versements et ajustements conservés', () async {
      final id = await addAllowance(first: DateTime(2026, 1, 5), last: DateTime(2026, 6, 5), amount: 100, label: 'Acme é');
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 3, 10));
      await provider.updateFuelAllowanceTransaction((await payments(id))[1].transaction.id, 75);

      await importer.importFromBytes((await exporter.buildExportBundle()).bytes);

      final allowance = (await CarService(db2).getCarFuelAllowances((await db2.select(db2.cars).get()).single.id)).single;
      expect((allowance.label, allowance.amount, allowance.lastPayment), ('Acme é', 100.0, DateTime(2026, 6, 5)));
      final imported = await CarService(db2).getFuelAllowanceHistory(allowance.id);
      expect(imported.map((t) => t.transaction.price), [100.0, 75.0, 100.0]);
      expect(imported.map((t) => t.isAdjusted), [false, true, false]);

      // la prime importée continue à générer sans dupliquer l'existant
      await refreshFuelAllowanceTransactions(db2, now: DateTime(2026, 3, 10));
      expect(await CarService(db2).getFuelAllowanceHistory(allowance.id), hasLength(3));
    });

    test('export sans la liste des primes : versements importés comme transactions simples, sans erreur', () async {
      await addAllowance(first: DateTime(2026, 1, 5));
      await refreshFuelAllowanceTransactions(db, now: DateTime(2026, 2, 10));
      final archive = ZipDecoder().decodeBytes((await exporter.buildExportBundle()).bytes);
      final data = jsonDecode(utf8.decode(archive.findFile('data.json')!.readBytes()!)) as Map<String, dynamic>..remove('fuelAllowances');

      final result = await importer.importFromBytes(Uint8List.fromList(utf8.encode(jsonEncode(data))));
      expect(result.transactions, 2);
      expect(await db2.select(db2.fuelAllowances).get(), isEmpty);
      expect(await db2.select(db2.fuelAllowanceHistory).get(), isEmpty); // pas de prime à laquelle les rattacher
      expect((await db2.select(db2.transactions).get()).map((t) => t.category), ['fuel_allowance', 'fuel_allowance']); // conservés comme gains
    });

    test('primes corrompues ou incomplètes ignorées, intitulé trop long tronqué', () async {
      await addAllowance(first: DateTime(2026, 1, 5));
      final archive = ZipDecoder().decodeBytes((await exporter.buildExportBundle()).bytes);
      final data = jsonDecode(utf8.decode(archive.findFile('data.json')!.readBytes()!)) as Map<String, dynamic>;
      final good = Map<String, dynamic>.from((data['fuelAllowances'] as List).single as Map);
      data['fuelAllowances'] = [
        {...good, 'label': 'x' * 50},
        {'id': 9, 'carId': good['carId']}, // sans montant ni date
        {...good, 'id': 10, 'amount': null},
        'n\'importe quoi',
      ];
      await importer.importFromBytes(Uint8List.fromList(utf8.encode(jsonEncode(data))));
      final imported = await db2.select(db2.fuelAllowances).get();
      expect(imported, hasLength(1));
      expect(imported.single.label.length, 32);
    });

    test('restauration : le marqueur de vérification quotidienne est effacé', () async {
      await db.into(db.metadatas).insertOnConflictUpdate(MetadatasCompanion(key: const Value('fuelAllowanceLastCheck'), dateValue1: Value(DateTime(2026, 1, 1))));
      await importer.importFromBytes((await exporter.buildExportBundle()).bytes);
      await db2.into(db2.metadatas).insertOnConflictUpdate(MetadatasCompanion(key: const Value('fuelAllowanceLastCheck'), dateValue1: Value(DateTime(2026, 1, 1))));
      await importer.importFromBytes((await exporter.buildExportBundle()).bytes, replaceExisting: true);
      expect(await db2.select(db2.metadatas).get(), isEmpty);
    });
  });

  test('migration réelle v8 -> v9 : tables créées, données conservées', () async {
    final path = '${tmp.path}/v8.db';
    final raw = sqlite.sqlite3.open(path);
    raw.execute('CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, license_plate TEXT NOT NULL, brand TEXT NOT NULL, model TEXT, year INTEGER, fuel_capacity REAL NOT NULL, fuel_type TEXT NOT NULL)');
    raw.execute('CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE, date INTEGER NOT NULL, price REAL NOT NULL, category TEXT NOT NULL, kilometers INTEGER)');
    raw.execute("INSERT INTO cars (license_plate, brand, fuel_capacity, fuel_type) VALUES ('AA', 'Opel', 50, 'diesel')");
    raw.execute("INSERT INTO transactions (car_id, date, price, category) VALUES (1, 0, 42, 'fuel')");
    raw.execute('PRAGMA user_version = 8');
    raw.dispose();

    final migrated = _MigrationDb(NativeDatabase(File(path)));
    addTearDown(migrated.close);
    expect((await migrated.select(migrated.transactions).get()).single.price, 42);
    Future<List<String>> columns(String table) async => (await migrated.customSelect('PRAGMA table_info($table)').get()).map((r) => r.read<String>('name')).toList();
    expect(await columns('fuel_allowances'), containsAll(['id', 'car_id', 'label', 'amount', 'first_payment', 'last_payment']));
    expect(await columns('fuel_allowance_history'), containsAll(['transaction_id', 'allowance_id', 'expected_amount']));
  });

  group('écran de la prime', () {
    late Car car;

    Future<void> pump(WidgetTester tester, {int? allowanceId}) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(ChangeNotifierProvider<CarProvider>.value(
          value: provider,
          child: MaterialApp(home: FuelAllowancePage(car: car, allowanceId: allowanceId)),
        ));
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
    }

    /// Les opérations en base s'enchaînent en temps réel (plusieurs requêtes l'une après l'autre) : plusieurs tours.
    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 5; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
        await tester.pump(const Duration(milliseconds: 300)); // fait aussi avancer les animations (fermeture des boîtes de dialogue)
      }
    }

    setUp(() async {
      car = (await db.select(db.cars).get()).single;
    });

    testWidgets('nouvelle prime : montant obligatoire, puis enregistrée avec sa période', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Requis'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Employeur ou intitulé (optionnel)'), 'Ma boîte');
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant mensuel'), '85,5');
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final saved = (await tester.runAsync(() => provider.reader.getCarFuelAllowances(car.id)))!.single;
      expect((saved.label, saved.amount, saved.lastPayment), ('Ma boîte', 85.5, null));
      // premier versement = aujourd'hui : généré immédiatement
      final history = (await tester.runAsync(() => provider.reader.getFuelAllowanceHistory(saved.id)))!;
      expect(history, hasLength(1));
      expect(history.single.transaction.price, 85.5);
    });

    testWidgets('montant nul ou négatif refusé', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant mensuel'), '0');
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Doit être un nombre positif'), findsOneWidget);
    });

    testWidgets('prime existante : statut, historique, versement modifié marqué « Ajusté »', (tester) async {
      final now = DateTime.now();
      final id = await tester.runAsync(() async {
        final id = await addAllowance(first: DateTime(now.year, now.month - 2, 1), amount: 100);
        await refreshFuelAllowanceTransactions(db);
        return id;
      });
      await pump(tester, allowanceId: id);
      expect(find.text('En cours'), findsOneWidget);
      expect(find.text('Arrêter la prime'), findsOneWidget);
      expect(find.textContaining('Versements (3)'), findsOneWidget);

      await tester.tap(find.byTooltip('Modifier ce versement').first);
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant versé'), '60');
      await tester.tap(find.text('Valider'));
      await settle(tester);

      expect(find.text('Ajusté'), findsOneWidget);
      expect(find.textContaining('60.00 €'), findsWidgets);
    });

    testWidgets('« appliquer aux prochains versements » met à jour le montant mensuel affiché', (tester) async {
      final now = DateTime.now();
      final id = await tester.runAsync(() async {
        final id = await addAllowance(first: DateTime(now.year, now.month - 1, 1), amount: 100);
        await refreshFuelAllowanceTransactions(db);
        return id;
      });
      await pump(tester, allowanceId: id);

      await tester.tap(find.byTooltip('Modifier ce versement').first);
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant versé'), '130');
      await tester.tap(find.text('Appliquer ce montant aux prochains versements'));
      await tester.pump();
      await tester.tap(find.text('Valider'));
      await settle(tester);

      expect((await tester.runAsync(() => provider.reader.getCarFuelAllowances(car.id)))!.single.amount, 130);
      expect(find.widgetWithText(TextFormField, '130'), findsOneWidget);
    });

    testWidgets('arrêter la prime : date de fin enregistrée, bouton de reprise proposé', (tester) async {
      final now = DateTime.now();
      final id = await tester.runAsync(() async {
        final id = await addAllowance(first: DateTime(now.year, now.month - 1, 1), amount: 100);
        await refreshFuelAllowanceTransactions(db);
        return id;
      });
      await pump(tester, allowanceId: id);

      await tester.tap(find.text('Arrêter la prime'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arrêter')); // confirmation du sélecteur de date (aujourd'hui par défaut)
      await settle(tester);

      final stopped = (await tester.runAsync(() => provider.reader.getCarFuelAllowances(car.id)))!.single;
      expect(stopped.lastPayment, DateUtils.dateOnly(now));
      expect(find.textContaining('Reprendre la prime'), findsOneWidget);

      await tester.tap(find.textContaining('Reprendre la prime'));
      await settle(tester);
      expect((await tester.runAsync(() => provider.reader.getCarFuelAllowances(car.id)))!.single.lastPayment, isNull);
    });

    testWidgets('suppression : confirmée, prime et versements supprimés', (tester) async {
      final now = DateTime.now();
      final id = await tester.runAsync(() async {
        final id = await addAllowance(first: DateTime(now.year, now.month - 1, 1), amount: 100);
        await refreshFuelAllowanceTransactions(db);
        return id;
      });
      await pump(tester, allowanceId: id);

      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
      await settle(tester);

      expect(await tester.runAsync(() => db.select(db.fuelAllowances).get()), isEmpty);
      expect(await tester.runAsync(() => db.select(db.transactions).get()), isEmpty);
    });
  });
}
