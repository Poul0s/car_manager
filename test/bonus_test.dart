import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Expense/Details/Bonus.dart';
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
  late AttachmentService attachments;
  late CarProvider provider;
  late int carId;

  Future<int> addBonus({String title = 'Prime de fin d\'année', String description = '', double amount = 250, DateTime? date, AttachmentDraft? draft, int? forCar}) async {
    await provider.addBonusEntry(
      TransactionsCompanion(carId: Value(forCar ?? carId), date: Value(date ?? DateTime(2026, 3, 1)), price: Value(amount), category: const Value('bonus')),
      BonusesCompanion(title: Value(title), description: Value(description)),
      attachmentDraft: draft,
    );
    return (await db.select(db.bonuses).get()).last.transactionId;
  }

  Future<PendingAttachment> makeFile(String name, List<int> content) async {
    final f = File('${tmp.path}/src_$name');
    await f.writeAsBytes(content);
    return PendingAttachment(sourcePath: f.path, fileName: name, size: content.length);
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('bonus_test');
    db = AppDatabase(NativeDatabase.memory());
    attachments = AttachmentService(db, baseDir: Directory('${tmp.path}/store'));
    provider = CarProvider(db, CarService(db), attachmentService: attachments);
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  group('données', () {
    test('ajout, relecture comme BonusTransaction (description multi-ligne conservée), modification', () async {
      final id = await addBonus(description: 'Versée par la direction\nSuite au bon trimestre', amount: 250.5);

      final all = await provider.reader.getCarTransactions(carId);
      final bonus = all.whereType<BonusTransaction>().single;
      expect((bonus.bonus.title, bonus.transaction.price, bonus.transaction.category, bonus.transaction.kilometers), ('Prime de fin d\'année', 250.5, 'bonus', null));
      expect(bonus.bonus.description, contains('\n'));

      await provider.updateBonusEntry(
        id,
        TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2026, 3, 2)), price: const Value(300), category: const Value('bonus')),
        const BonusesCompanion(title: Value('Nouveau titre'), description: Value('')),
      );
      final edited = (await provider.reader.getCarBonusHistory(carId)).single;
      expect((edited.bonus.title, edited.bonus.description, edited.transaction.price), ('Nouveau titre', '', 300.0));
      expect(await db.select(db.transactions).get(), hasLength(1)); // modifié, pas dupliqué
    });

    test('historique : par voiture, du plus récent au plus ancien', () async {
      final other = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Autre', licensePlate: 'BB', fuelCapacity: 40, fuelType: 'essence'));
      await addBonus(title: 'Ancien', date: DateTime(2026, 1, 1));
      await addBonus(title: 'Récent', date: DateTime(2026, 3, 1));
      await addBonus(title: 'Autre voiture', date: DateTime(2026, 2, 1), forCar: other);
      expect((await provider.reader.getCarBonusHistory(carId)).map((b) => b.bonus.title), ['Récent', 'Ancien']);
    });

    test('c\'est un gain pour les statistiques, rangé sous la catégorie « bonus »', () async {
      await addBonus(amount: 200);
      await addBonus(amount: 50, date: DateTime(2026, 3, 5));
      final financial = calculateFinancialSummarySync(await provider.reader.getCarTransactions(carId, dateAsc: true), DateTime(2026, 1, 1), DateTime(2026, 3, 31));
      expect(financial.totalGains, 250);
      expect(financial.gainByCategory['bonus'], 250);
      expect(financial.totalExpenses, 0);
    });

    test('suppression : le bonus et ses pièces jointes (fichiers compris) disparaissent', () async {
      final id = await addBonus(draft: AttachmentDraft()..addPending(await makeFile('fiche.pdf', [1, 2, 3])));
      expect(await attachments.forTransaction(id), hasLength(1));
      expect(await (await attachments.directory).list().toList(), hasLength(1));

      await provider.deleteTransaction(id);
      expect(await db.select(db.bonuses).get(), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
      expect(await (await attachments.directory).list().toList(), isEmpty);
    });

    test('justificatifs ajoutés puis retirés à la modification', () async {
      final id = await addBonus(draft: AttachmentDraft()..addPending(await makeFile('a.pdf', [1]))..addPending(await makeFile('b.pdf', [2])));
      final existing = await attachments.forTransaction(id);
      final draft = AttachmentDraft()..setExisting(existing);
      draft.markRemoved(existing.first);
      await provider.updateBonusEntry(
        id,
        TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2026, 3, 1)), price: const Value(250), category: const Value('bonus')),
        const BonusesCompanion(title: Value('X'), description: Value('')),
        attachmentDraft: draft,
      );
      expect(await attachments.forTransaction(id), hasLength(1));
      expect(await (await attachments.directory).list().toList(), hasLength(1));
    });

    test('supprimer la voiture supprime ses bonus (cascade)', () async {
      await addBonus();
      await provider.deleteCar(carId);
      expect(await db.select(db.bonuses).get(), isEmpty);
      expect(await db.select(db.transactions).get(), isEmpty);
    });
  });

  group('export / import', () {
    late AppDatabase db2;
    late ExportService exporter;
    late ExportService importer;

    setUp(() {
      db2 = AppDatabase(NativeDatabase.memory());
      exporter = ExportService(db, CarService(db), attachments);
      importer = ExportService(db2, CarService(db2), AttachmentService(db2, baseDir: Directory('${tmp.path}/store2')));
    });
    tearDown(() => db2.close());

    test('aller-retour : bonus, description accentuée et justificatif conservés', () async {
      await addBonus(title: 'Prime é', description: 'Détails\nsur 2 lignes', amount: 123.45, draft: AttachmentDraft()..addPending(await makeFile('fiche.pdf', [9, 9])));
      final result = await importer.importFromBytes((await exporter.buildExportBundle()).bytes);
      expect(result.attachments, 1);

      final bonus = (await CarService(db2).getCarTransactions(null)).whereType<BonusTransaction>().single;
      expect((bonus.bonus.title, bonus.bonus.description, bonus.transaction.price), ('Prime é', 'Détails\nsur 2 lignes', 123.45));
      final files = await AttachmentService(db2, baseDir: Directory('${tmp.path}/store2')).forTransaction(bonus.transaction.id);
      expect(files.single.fileName, 'fiche.pdf');
    });

    test('ancien export sans bonus toujours importable ; restauration remplace les bonus', () async {
      await addBonus(title: 'Avant');
      final bundle = await exporter.buildExportBundle();

      final data = jsonDecode(utf8.decode(ZipDecoder().decodeBytes(bundle.bytes).findFile('data.json')!.readBytes()!)) as Map<String, dynamic>;
      data['transactions'] = (data['transactions'] as List).where((t) => t['type'] != 'bonus').toList();
      final result = await importer.importFromBytes(Uint8List.fromList(utf8.encode(jsonEncode(data))));
      expect(result.transactions, 0);

      await importer.importFromBytes(bundle.bytes);
      await importer.importFromBytes(bundle.bytes, replaceExisting: true);
      expect(await db2.select(db2.bonuses).get(), hasLength(1)); // remplacé, pas cumulé
    });
  });

  test('migration réelle v9 -> v10 : table créée, données conservées', () async {
    final path = '${tmp.path}/v9.db';
    final raw = sqlite.sqlite3.open(path);
    raw.execute('CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, license_plate TEXT NOT NULL, brand TEXT NOT NULL, model TEXT, year INTEGER, fuel_capacity REAL NOT NULL, fuel_type TEXT NOT NULL)');
    raw.execute('CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE, date INTEGER NOT NULL, price REAL NOT NULL, category TEXT NOT NULL, kilometers INTEGER)');
    raw.execute("INSERT INTO cars (license_plate, brand, fuel_capacity, fuel_type) VALUES ('AA', 'Opel', 50, 'diesel')");
    raw.execute("INSERT INTO transactions (car_id, date, price, category) VALUES (1, 0, 42, 'fuel')");
    raw.execute('PRAGMA user_version = 9');
    raw.dispose();

    final migrated = _MigrationDb(NativeDatabase(File(path)));
    addTearDown(migrated.close);
    expect((await migrated.select(migrated.transactions).get()).single.price, 42);
    final columns = (await migrated.customSelect('PRAGMA table_info(bonuses)').get()).map((r) => r.read<String>('name'));
    expect(columns, containsAll(['transaction_id', 'title', 'description']));
  });

  group('écran', () {
    late Car car;

    Future<void> pump(WidgetTester tester, {BonusTransaction? transaction}) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(ChangeNotifierProvider<CarProvider>.value(
          value: provider,
          child: MaterialApp(home: BonusPage(car: car, transaction: transaction)),
        ));
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
    }

    /// Les opérations en base s'enchaînent en temps réel : plusieurs tours (et les animations avancent).
    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 5; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    setUp(() async {
      car = (await db.select(db.cars).get()).single;
    });

    testWidgets('intitulé et montant obligatoires, montant positif', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Requis'), findsNWidgets(2));
      expect(await tester.runAsync(() => db.select(db.bonuses).get()), isEmpty);

      await tester.enterText(find.widgetWithText(TextFormField, 'Intitulé'), 'Vente');
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant gagné'), '0');
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Doit être supérieur à 0'), findsOneWidget);
    });

    testWidgets('saisie complète : enregistrée (virgule décimale, description multi-ligne)', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Intitulé'), 'Remboursement péage');
      await tester.enterText(find.widgetWithText(TextFormField, 'Description (optionnelle)'), 'Ligne 1\nLigne 2');
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant gagné'), '37,5');
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final saved = (await tester.runAsync(() => provider.reader.getCarBonusHistory(car.id)))!.single;
      expect((saved.bonus.title, saved.bonus.description, saved.transaction.price), ('Remboursement péage', 'Ligne 1\nLigne 2', 37.5));
      expect(DateUtils.dateOnly(saved.transaction.date), DateUtils.dateOnly(DateTime.now()));
    });

    testWidgets('modification : champs préremplis, enregistrement met à jour sans dupliquer', (tester) async {
      final id = await tester.runAsync(() => addBonus(title: 'Prime', amount: 200, description: 'Détail'));
      final existing = (await tester.runAsync(() => provider.reader.getCarBonusHistory(car.id)))!.single;
      expect(id, isNotNull);
      await pump(tester, transaction: existing);

      expect(find.widgetWithText(TextFormField, 'Prime'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '200'), findsOneWidget); // sans « .0 »
      await tester.enterText(find.widgetWithText(TextFormField, 'Montant gagné'), '260');
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final history = (await tester.runAsync(() => provider.reader.getCarBonusHistory(car.id)))!;
      expect(history, hasLength(1));
      expect(history.single.transaction.price, 260);
    });

    testWidgets('suppression confirmée', (tester) async {
      await tester.runAsync(() => addBonus());
      final existing = (await tester.runAsync(() => provider.reader.getCarBonusHistory(car.id)))!.single;
      await pump(tester, transaction: existing);

      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
      await settle(tester);
      expect(await tester.runAsync(() => db.select(db.bonuses).get()), isEmpty);
      expect(await tester.runAsync(() => db.select(db.transactions).get()), isEmpty);
    });
  });
}
