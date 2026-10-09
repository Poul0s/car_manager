import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/claim_launcher.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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
  late AttachmentService service;
  late CarProvider provider;
  late int carId;

  Future<PendingAttachment> makeFile(String name, List<int> content, {String kind = AttachmentKind.file}) async {
    final f = File('${tmp.path}/src_$name');
    await f.writeAsBytes(content);
    return PendingAttachment(sourcePath: f.path, fileName: name, size: content.length, kind: kind);
  }

  Future<int> addRepair({
    String title = 'Accident parking',
    bool hasQuote = true,
    List<RepairItemsCompanion> items = const [],
    AttachmentDraft? draft,
    double price = 0,
  }) async {
    final error = await provider.addRepairEntry(
      carId,
      TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2025, 6, 1)), price: Value(price), category: const Value('repair')),
      RepairsCompanion(title: Value(title), description: const Value('Choc à l\'arrière\nPare-chocs enfoncé'), hasQuote: Value(hasQuote)),
      items,
      attachmentDraft: draft,
    );
    expect(error, false);
    return (await db.select(db.repairs).get()).last.transactionId;
  }

  RepairItemsCompanion item(String label, double price, bool paid) =>
      RepairItemsCompanion(label: Value(label), price: Value(price), paid: Value(paid));

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('repair_test');
    db = AppDatabase(NativeDatabase.memory());
    service = AttachmentService(db, baseDir: Directory('${tmp.path}/store'));
    provider = CarProvider(db, CarService(db), attachmentService: service);
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  group('réparations', () {
    test('ajout avec lignes, photos et pièces jointes ; relu comme RepairTransaction', () async {
      final draft = AttachmentDraft()
        ..addPending(await makeFile('choc.jpg', [1, 2, 3], kind: AttachmentKind.photo))
        ..addPending(await makeFile('devis.pdf', [4, 5], kind: AttachmentKind.file));
      final txId = await addRepair(
        items: [item('Pare-chocs', 450, true), item('Peinture', 300, false)],
        draft: draft,
        price: 450,
      );

      final all = await provider.reader.getCarTransactions(carId);
      final repair = all.whereType<RepairTransaction>().single;
      expect(repair.repair.title, 'Accident parking');
      expect(repair.repair.description, contains('\n')); // description multi-ligne conservée
      expect(repair.repair.hasQuote, true);
      expect(repair.transaction.price, 450);

      final items = await provider.reader.getRepairItems(txId);
      expect(items.map((i) => (i.label, i.price, i.paid)), [('Pare-chocs', 450.0, true), ('Peinture', 300.0, false)]);

      final files = await service.forTransaction(txId);
      expect(files.map((f) => (f.fileName, f.kind)).toSet(), {('choc.jpg', 'photo'), ('devis.pdf', 'file')});

      expect((await provider.reader.getCarRepairHistory(carId)).length, 1);
    });

    test('modification : les lignes sont remplacées, un retrait de photo supprime le fichier', () async {
      final txId = await addRepair(
        items: [item('A', 10, true), item('B', 20, true)],
        draft: AttachmentDraft()..addPending(await makeFile('p.jpg', [1], kind: AttachmentKind.photo)),
      );
      final existing = await service.forTransaction(txId);
      final draft = AttachmentDraft()..setExisting(existing);
      draft.markRemoved(existing.single);

      await provider.updateRepairEntry(
        txId,
        TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2025, 6, 1)), price: const Value(5), category: const Value('repair')),
        const RepairsCompanion(title: Value('Nouveau titre'), description: Value(''), hasQuote: Value(false)),
        [item('C', 5, true)],
        attachmentDraft: draft,
      );

      expect((await provider.reader.getRepairItems(txId)).map((i) => i.label), ['C']);
      expect((await db.select(db.repairs).get()).single.title, 'Nouveau titre');
      expect(await service.forTransaction(txId), isEmpty);
      expect(await (await service.directory).list().toList(), isEmpty);
    });

    test('suppression : lignes, détails et fichiers supprimés', () async {
      final txId = await addRepair(
        items: [item('A', 10, true)],
        draft: AttachmentDraft()..addPending(await makeFile('p.jpg', [1], kind: AttachmentKind.photo)),
      );
      await provider.deleteTransaction(txId);
      expect(await db.select(db.repairs).get(), isEmpty);
      expect(await db.select(db.repairItems).get(), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
      expect(await (await service.directory).list().toList(), isEmpty);
    });

    test('statistiques : la réparation est une dépense, pas un gain', () async {
      await addRepair(price: 450, items: [item('A', 450, true)]);
      final all = await provider.reader.getCarTransactions(carId);
      final financial = calculateFinancialSummarySync(all, DateTime(2025, 1, 1), DateTime(2025, 12, 31));
      expect(financial.totalExpenses, 450);
      expect(financial.totalGains, 0);
      expect(financial.expenseByCategory['repair'], 450);
    });
  });

  test('generateCurve : se termine quand la fin de période est en décembre (boucle infinie avant)', () {
    final points = generateCurve(DateTime(2025, 12, 5), DateTime(2026, 12, 5), false);
    expect(points.length, 13);
    expect(points.first.date, DateTime(2025, 12));
    expect(points.last.date, DateTime(2026, 12));
    expect(generateCurve(DateTime(2025, 1, 1), DateTime(2025, 12, 31), false).length, 12);
    expect(generateCurve(DateTime(2025, 3, 1), DateTime(2025, 6, 1), false).length, 4);
  });

  group('constat sur l\'assurance', () {
    test('champs de constat enregistrés + PDF du constat en pièce jointe de type claim', () async {
      final id = await provider.addInsurance(
        carId,
        InsuranceCompanion.insert(
          carId: carId, firstPayment: DateTime(2030, 1, 1), active: true, price: 10,
          company: const Value('Acme'), type: const Value('Tiers'),
          claimUrl: const Value('https://acme.example/sinistre'), claimNote: const Value('Appeler le 0102030405'),
          claimAppPackage: const Value('com.acme.app'), claimAppName: const Value('Acme'),
        ),
        attachmentDraft: AttachmentDraft()..addPending(await makeFile('constat.pdf', [9], kind: AttachmentKind.claim)),
      );
      final ins = (await provider.reader.getCarInsurances(carId)).single;
      expect((ins.claimUrl, ins.claimNote, ins.claimAppPackage, ins.claimAppName),
          ('https://acme.example/sinistre', 'Appeler le 0102030405', 'com.acme.app', 'Acme'));
      expect((await service.forInsurance(id)).single.kind, AttachmentKind.claim);
    });

    test('parseWebUrl : schéma ajouté, adresses invalides refusées', () {
      expect(ClaimLauncher.parseWebUrl('acme.fr/sinistre')?.toString(), 'https://acme.fr/sinistre');
      expect(ClaimLauncher.parseWebUrl(' http://acme.fr ')?.toString(), 'http://acme.fr');
      expect(ClaimLauncher.parseWebUrl(''), isNull);
      expect(ClaimLauncher.parseWebUrl('pas une adresse'), isNull);
      expect(ClaimLauncher.parseWebUrl('javascript://x.y'), isNull);
      expect(ClaimLauncher.parseWebUrl('ftp://acme.fr'), isNull);
      expect(ClaimLauncher.parseWebUrl('localhost'), isNull);
    });
  });

  group('export / import v3', () {
    late AppDatabase db2;
    late AttachmentService service2;
    late ExportService export1;
    late ExportService import2;

    setUp(() {
      db2 = AppDatabase(NativeDatabase.memory());
      service2 = AttachmentService(db2, baseDir: Directory('${tmp.path}/store2'));
      export1 = ExportService(db, CarService(db), service);
      import2 = ExportService(db2, CarService(db2), service2);
    });
    tearDown(() => db2.close());

    test('aller-retour : réparation, lignes, photo, constat d\'assurance', () async {
      await addRepair(
        items: [item('Pare-chocs', 450, true), item('Peinture', 300, false)],
        price: 450,
        draft: AttachmentDraft()
          ..addPending(await makeFile('choc é.jpg', [1, 2, 3], kind: AttachmentKind.photo))
          ..addPending(await makeFile('devis.pdf', [4], kind: AttachmentKind.file)),
      );
      final insId = await provider.addInsurance(
        carId,
        InsuranceCompanion.insert(
          carId: carId, firstPayment: DateTime(2030, 1, 1), active: true, price: 10,
          company: const Value('Acme'), type: const Value('Tiers'),
          claimUrl: const Value('https://acme.example'), claimNote: const Value('Note é'),
          claimAppPackage: const Value('com.acme.app'), claimAppName: const Value('Acme App'),
        ),
        attachmentDraft: AttachmentDraft()..addPending(await makeFile('constat.pdf', [9, 9], kind: AttachmentKind.claim)),
      );
      expect(insId, isPositive);

      final result = await import2.importFromBytes(await export1.buildExportArchive());
      expect(result.attachments, 3);

      final repair = (await CarService(db2).getCarTransactions(null)).whereType<RepairTransaction>().single;
      expect(repair.repair.title, 'Accident parking');
      expect(repair.repair.hasQuote, true);
      final items = await CarService(db2).getRepairItems(repair.transaction.id);
      expect(items.map((i) => (i.label, i.price, i.paid)), [('Pare-chocs', 450.0, true), ('Peinture', 300.0, false)]);

      final files = await service2.forTransaction(repair.transaction.id);
      expect(files.map((f) => (f.fileName, f.kind)).toSet(), {('choc é.jpg', 'photo'), ('devis.pdf', 'file')});

      final ins = (await db2.select(db2.insurance).get()).single;
      expect((ins.claimUrl, ins.claimNote, ins.claimAppPackage, ins.claimAppName), ('https://acme.example', 'Note é', 'com.acme.app', 'Acme App'));
      final claim = (await service2.forInsurance(ins.id)).single;
      expect(claim.kind, AttachmentKind.claim);
      expect(await (await service2.fileOf(claim))!.readAsBytes(), [9, 9]);
    });

    test('export v2 (sans repairItems, pièces jointes sans type) toujours importable', () async {
      await addRepair(items: [item('A', 10, true)], price: 10, draft: AttachmentDraft()..addPending(await makeFile('f.pdf', [1])));
      final archive = ZipDecoder().decodeBytes(await export1.buildExportArchive());
      final data = jsonDecode(utf8.decode(archive.findFile('data.json')!.readBytes()!)) as Map<String, dynamic>
        ..remove('repairItems')
        ..['version'] = 2;
      for (final a in data['attachments'] as List) {
        (a as Map).remove('kind');
      }
      final rebuilt = Archive();
      for (final f in archive) {
        rebuilt.addFile(f.name == 'data.json' ? ArchiveFile.bytes('data.json', utf8.encode(jsonEncode(data))) : ArchiveFile.bytes(f.name, f.readBytes()!));
      }

      final result = await import2.importFromBytes(ZipEncoder().encodeBytes(rebuilt));
      expect(result.transactions, 1);
      expect(await db2.select(db2.repairItems).get(), isEmpty);
      expect((await db2.select(db2.attachments).get()).single.kind, AttachmentKind.file);
    });

    test('lignes de réparation corrompues ignorées, champs manquants complétés', () async {
      final txId = await addRepair(items: [item('A', 10, true)], price: 10);
      final archive = ZipDecoder().decodeBytes(await export1.buildExportArchive());
      final data = jsonDecode(utf8.decode(archive.findFile('data.json')!.readBytes()!)) as Map<String, dynamic>;
      data['repairItems'] = [
        {'id': 1, 'transactionId': txId}, // sans label / prix / paid
        {'label': 'sans id'},
        'n\'importe quoi',
        {'id': 3, 'transactionId': 9999, 'label': 'parent inconnu', 'price': 1.0, 'paid': true},
      ];
      final result = await import2.importFromBytes(Uint8List.fromList(utf8.encode(jsonEncode(data))));
      expect(result.transactions, 1);
      final items = await db2.select(db2.repairItems).get();
      expect(items.single.label, 'Poste');
      expect(items.single.price, 0);
      expect(items.single.paid, true);
    });
  });

  group('migration réelle', () {
    // Schémas minimaux des tables modifiées par la migration, tels qu'ils existaient avant.
    const cars = 'CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, license_plate TEXT NOT NULL, brand TEXT NOT NULL, model TEXT, year INTEGER, fuel_capacity REAL NOT NULL, fuel_type TEXT NOT NULL)';
    const transactions = 'CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE, date INTEGER NOT NULL, price REAL NOT NULL, category TEXT NOT NULL, kilometers INTEGER)';

    Future<List<String>> columnsOf(AppDatabase d, String table) async =>
        (await d.customSelect('PRAGMA table_info($table)').get()).map((r) => r.read<String>('name')).toList();

    Future<AppDatabase> openAt(String path, List<String> setupSql, int version) async {
      final raw = sqlite.sqlite3.open(path);
      for (final stmt in [cars, transactions, ...setupSql]) {
        raw.execute(stmt);
      }
      raw.execute("INSERT INTO cars (license_plate, brand, fuel_capacity, fuel_type) VALUES ('AA', 'Opel', 50, 'diesel')");
      raw.execute('PRAGMA user_version = $version');
      raw.dispose();
      return _MigrationDb(NativeDatabase(File(path)));
    }

    test('v6 -> v7 : colonnes ajoutées, données conservées, kind = file par défaut', () async {
      final d = await openAt('${tmp.path}/v6.db', [
        'CREATE TABLE insurance (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id), first_payment INTEGER NOT NULL, last_payment INTEGER, active INTEGER NOT NULL, price REAL NOT NULL, renewal_price REAL, company TEXT NOT NULL DEFAULT \'\', type TEXT NOT NULL DEFAULT \'\')',
        'CREATE TABLE attachments (id INTEGER PRIMARY KEY AUTOINCREMENT, transaction_id INTEGER REFERENCES transactions(id), insurance_id INTEGER REFERENCES insurance(id), file_name TEXT NOT NULL, stored_name TEXT NOT NULL, size INTEGER NOT NULL, added_at INTEGER NOT NULL)',
        "INSERT INTO insurance (car_id, first_payment, active, price, company, type) VALUES (1, 0, 1, 12.5, 'Acme', 'Tiers')",
        "INSERT INTO attachments (insurance_id, file_name, stored_name, size, added_at) VALUES (1, 'contrat.pdf', 's1', 3, 0)",
      ], 6);
      addTearDown(d.close);

      final ins = (await d.select(d.insurance).get()).single; // lecture = migration exécutée
      expect((ins.company, ins.price, ins.claimUrl, ins.claimAppPackage), ('Acme', 12.5, null, null));
      expect((await d.select(d.attachments).get()).single.kind, AttachmentKind.file);
      expect(await columnsOf(d, 'repairs'), containsAll(['transaction_id', 'title', 'description', 'has_quote']));
      expect(await columnsOf(d, 'repair_items'), containsAll(['id', 'transaction_id', 'label', 'price', 'paid']));
      expect(await columnsOf(d, 'insurance'), containsAll(['claim_url', 'claim_note', 'claim_app_package', 'claim_app_name']));
    });

    test('v3 -> v7 : toutes les colonnes manquantes ajoutées sans doublon', () async {
      final d = await openAt('${tmp.path}/v3.db', [
        'CREATE TABLE insurance (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id), first_payment INTEGER NOT NULL, last_payment INTEGER, active INTEGER NOT NULL, price REAL NOT NULL)',
        'CREATE TABLE insurance_history (transaction_id INTEGER PRIMARY KEY REFERENCES transactions(id), insurance_id INTEGER REFERENCES insurance(id))',
        'CREATE TABLE metadatas (key TEXT PRIMARY KEY, string_value1 TEXT, string_value2 TEXT, string_value3 TEXT, date_value1 INTEGER, date_value2 INTEGER, date_value3 INTEGER, int_value1 INTEGER, int_value2 INTEGER, int_value3 INTEGER, real_value1 REAL, real_value2 REAL, real_value3 REAL)',
        'INSERT INTO insurance (car_id, first_payment, active, price) VALUES (1, 0, 1, 30)',
      ], 3);
      addTearDown(d.close);

      final ins = (await d.select(d.insurance).get()).single;
      expect((ins.price, ins.company, ins.type, ins.renewalPrice, ins.claimNote), (30.0, '', '', null, null));
      expect(await columnsOf(d, 'attachments'), contains('kind'));
      expect(await d.select(d.attachments).get(), isEmpty);
    });

    test('v1 -> v7 : création complète, aucune colonne en double', () async {
      final d = await openAt('${tmp.path}/v1.db', [], 1);
      addTearDown(d.close);
      expect(await d.select(d.cars).get(), hasLength(1));
      expect(await columnsOf(d, 'insurance'), containsAll(['company', 'claim_url']));
      expect(await columnsOf(d, 'attachments'), contains('kind'));
    });
  });
}
