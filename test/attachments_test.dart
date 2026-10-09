import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late AppDatabase db;
  late AttachmentService service;
  late CarProvider provider;
  late int carId;

  Future<PendingAttachment> makeFile(String name, List<int> content) async {
    final f = File('${tmp.path}/src_$name');
    await f.writeAsBytes(content);
    return PendingAttachment(sourcePath: f.path, fileName: name, size: content.length);
  }

  Future<List<String>> storedFiles() async => (await service.directory).list().map((e) => e.uri.pathSegments.last).toList();

  Future<int> addMaintenance(AttachmentDraft draft) async {
    final error = await provider.addMaintenanceEntry(
      carId,
      TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2025, 3, 1)), price: const Value(80), category: const Value('maintenance'), kilometers: const Value(1000)),
      const MaintenancesCompanion(type: Value('Vidange')),
      attachmentDraft: draft,
    );
    expect(error, false);
    return (await (db.select(db.maintenances)).get()).last.transactionId;
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('att_test');
    db = AppDatabase(NativeDatabase.memory());
    service = AttachmentService(db, baseDir: Directory('${tmp.path}/store'));
    provider = CarProvider(db, CarService(db), attachmentService: service);
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  test('ajout via le brouillon : fichier copié + ligne en base, la source reste intacte', () async {
    final draft = AttachmentDraft()..addPending(await makeFile('facture été.pdf', [1, 2, 3, 4]));
    final txId = await addMaintenance(draft);

    final list = await service.forTransaction(txId);
    expect(list.length, 1);
    expect(list.first.fileName, 'facture été.pdf');
    expect(list.first.size, 4);
    expect(list.first.storedName, isNot(contains(' ')));
    expect(await (await service.fileOf(list.first))!.readAsBytes(), [1, 2, 3, 4]);
    expect(File('${tmp.path}/src_facture été.pdf').existsSync(), true);
  });

  test('brouillon abandonné : rien n\'est écrit', () async {
    final draft = AttachmentDraft()..addPending(await makeFile('a.pdf', [1]));
    expect(await storedFiles(), isEmpty); // rien tant qu'on n'enregistre pas
    expect(draft.count, 1);
  });

  test('retrait d\'une pièce jointe à la modification : ligne et fichier supprimés', () async {
    final txId = await addMaintenance(AttachmentDraft()..addPending(await makeFile('a.pdf', [1]))..addPending(await makeFile('b.jpg', [2])));
    final existing = await service.forTransaction(txId);
    expect(existing.length, 2);

    final draft = AttachmentDraft()..setExisting(existing);
    draft.markRemoved(existing.first);
    expect(draft.count, 1);
    await provider.updateMaintenanceEntry(
      txId,
      TransactionsCompanion(id: Value(txId), carId: Value(carId), date: Value(DateTime(2025, 3, 1)), price: const Value(80), category: const Value('maintenance'), kilometers: const Value(1000)),
      const MaintenancesCompanion(type: Value('Vidange')),
      attachmentDraft: draft,
    );
    final after = await service.forTransaction(txId);
    expect(after.map((a) => a.id), [existing.last.id]);
    expect((await storedFiles()).length, 1);
  });

  test('suppression d\'une transaction / assurance / voiture : fichiers supprimés', () async {
    final tx1 = await addMaintenance(AttachmentDraft()..addPending(await makeFile('t1.pdf', [1])));
    final insId = await provider.addInsurance(
      carId,
      InsuranceCompanion.insert(carId: carId, firstPayment: DateTime(2030, 1, 1), active: true, price: 10, company: const Value('X'), type: const Value('Tiers')),
      attachmentDraft: AttachmentDraft()..addPending(await makeFile('contrat.pdf', [2])),
    );
    expect((await storedFiles()).length, 2);

    await provider.deleteTransaction(tx1);
    expect((await storedFiles()).length, 1);
    await provider.deleteInsurance(insId);
    expect(await storedFiles(), isEmpty);
    expect(await db.select(db.attachments).get(), isEmpty);

    // voiture : transactions + assurances
    await addMaintenance(AttachmentDraft()..addPending(await makeFile('t2.pdf', [3])));
    await provider.addInsurance(
      carId,
      InsuranceCompanion.insert(carId: carId, firstPayment: DateTime(2030, 1, 1), active: true, price: 10, company: const Value('X'), type: const Value('Tiers')),
      attachmentDraft: AttachmentDraft()..addPending(await makeFile('c2.pdf', [4])),
    );
    expect((await storedFiles()).length, 2);
    await provider.deleteCar(carId);
    expect(await storedFiles(), isEmpty);
    expect(await db.select(db.attachments).get(), isEmpty);
  });

  test('cleanupOrphans : supprime les fichiers sans ligne, garde les autres', () async {
    final txId = await addMaintenance(AttachmentDraft()..addPending(await makeFile('ok.pdf', [1])));
    final dir = await service.directory;
    await File('${dir.path}/orphelin.bin').writeAsBytes([9]);
    expect(await service.cleanupOrphans(), 1);
    final files = await storedFiles();
    expect(files.length, 1);
    expect(files.first, (await service.forTransaction(txId)).first.storedName);
  });

  group('export / import', () {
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

    test('aller-retour complet avec pièces jointes (entretien + assurance)', () async {
      final txId = await addMaintenance(AttachmentDraft()..addPending(await makeFile('facture été.pdf', List.generate(5000, (i) => i % 251))));
      final insId = await provider.addInsurance(
        carId,
        InsuranceCompanion.insert(carId: carId, firstPayment: DateTime(2025, 1, 10), lastPayment: Value(DateTime(2025, 3, 10)), active: true, price: 30, company: const Value('Assureur é'), type: const Value('Tiers')),
        attachmentDraft: AttachmentDraft()..addPending(await makeFile('contrat.pdf', [7, 7, 7])),
      );
      expect(insId, isPositive);

      final zip = await export1.buildExportArchive();
      final result = await import2.importFromBytes(zip);
      expect(result.cars, 1);
      expect(result.attachments, 2);
      expect(result.skippedAttachments, 0);

      // maintenance importée + sa pièce jointe
      final newTx = (await db2.select(db2.maintenances).get()).single.transactionId;
      final txAtt = await service2.forTransaction(newTx);
      expect(txAtt.single.fileName, 'facture été.pdf');
      expect(await (await service2.fileOf(txAtt.single))!.readAsBytes(), List.generate(5000, (i) => i % 251));

      // assurance importée + sa pièce jointe (id remappé)
      final newIns = (await db2.select(db2.insurance).get()).single;
      expect(newIns.company, 'Assureur é');
      final insAtt = await service2.forInsurance(newIns.id);
      expect(insAtt.single.fileName, 'contrat.pdf');
      expect(await (await service2.fileOf(insAtt.single))!.readAsBytes(), [7, 7, 7]);
      expect(txId, isPositive);
    });

    test('ancien export JSON (v1, sans pièces jointes) toujours importable', () async {
      await addMaintenance(AttachmentDraft());
      final archive = ZipDecoder().decodeBytes(await export1.buildExportArchive());
      final dataJson = utf8.decode(archive.findFile('data.json')!.readBytes()!);
      final old = jsonDecode(dataJson) as Map<String, dynamic>
        ..remove('attachments')
        ..['version'] = 1;
      final result = await import2.importFromBytes(Uint8List.fromList(utf8.encode(jsonEncode(old))));
      expect(result.cars, 1);
      expect(result.transactions, 1);
      expect(result.attachments, 0);
      expect(await db2.select(db2.attachments).get(), isEmpty);
    });

    test('fichier manquant dans l\'archive : pièce jointe ignorée, le reste est importé', () async {
      await addMaintenance(AttachmentDraft()..addPending(await makeFile('a.pdf', [1, 2])));
      final archive = ZipDecoder().decodeBytes(await export1.buildExportArchive());
      final stripped = Archive();
      for (final f in archive) {
        if (!f.name.startsWith('attachments/')) stripped.addFile(ArchiveFile.bytes(f.name, f.readBytes()!));
      }
      final result = await import2.importFromBytes(ZipEncoder().encodeBytes(stripped));
      expect(result.transactions, 1);
      expect(result.attachments, 0);
      expect(result.skippedAttachments, 1);
    });

    test('export : une pièce jointe dont le fichier a disparu n\'est pas exportée', () async {
      final txId = await addMaintenance(AttachmentDraft()..addPending(await makeFile('a.pdf', [1])));
      await service.deleteStoredFiles(await service.forTransaction(txId));
      final result = await import2.importFromBytes(await export1.buildExportArchive());
      expect(result.transactions, 1);
      expect(result.attachments, 0);
      expect(result.skippedAttachments, 0);
    });

    test('archive sans data.json : erreur claire, rien d\'importé', () async {
      final bad = Archive()..addFile(ArchiveFile.bytes('autre.txt', [1, 2, 3]));
      await expectLater(import2.importFromBytes(ZipEncoder().encodeBytes(bad)), throwsA(isA<FormatException>()));
      expect(await db2.select(db2.cars).get(), isEmpty);
    });
  });
}
