import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:car_manager/services/backup/backup_service.dart';
import 'package:car_manager/services/backup/backup_settings.dart';
import 'package:car_manager/services/backup/drive_destination.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Destination en mémoire.
class FakeDestination implements BackupDestination {
  final Map<String, Uint8List> files = {};
  final Map<String, DateTime> dates = {};
  int uploads = 0;
  Object? failWith; // exception à lever à la prochaine opération
  int _clock = 0;

  void _maybeFail() {
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<void> upload(String name, Uint8List bytes) async {
    _maybeFail();
    uploads++;
    files[name] = bytes;
    dates[name] = DateTime(2026, 1, 1).add(Duration(minutes: _clock++)); // ordre d'envoi = ordre chronologique
  }

  @override
  Future<List<BackupEntry>> list() async {
    _maybeFail();
    final entries = files.keys.map((n) => BackupEntry(id: n, name: n, size: files[n]!.length, createdAt: dates[n]!)).toList();
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<Uint8List> download(BackupEntry entry) async {
    _maybeFail();
    return files[entry.id]!;
  }

  @override
  Future<void> delete(BackupEntry entry) async {
    _maybeFail();
    files.remove(entry.id);
    dates.remove(entry.id);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late AppDatabase db;
  late AttachmentService attachments;
  late ExportService exportService;
  late FakeDestination destination;
  late SharedPreferencesAsync prefs;
  late DateTime now;
  late BackupService service;
  late int carId;

  Future<void> configure({BackupDestinationType type = BackupDestinationType.folder, BackupFrequency frequency = BackupFrequency.weekly}) async {
    await BackupSettings(destination: type, frequency: frequency, folderUri: 'content://tree/x').saveConfig(prefs);
  }

  Future<void> addMaintenance(String type) async {
    final id = await db.into(db.transactions).insert(TransactionsCompanion(
        carId: Value(carId), date: Value(DateTime(2025, 1, 1)), price: const Value(10), category: const Value('maintenance')));
    await db.into(db.maintenances).insert(MaintenancesCompanion(transactionId: Value(id), type: Value(type)));
  }

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    tmp = await Directory.systemTemp.createTemp('backup_test');
    db = AppDatabase(NativeDatabase.memory());
    attachments = AttachmentService(db, baseDir: Directory('${tmp.path}/store'));
    exportService = ExportService(db, CarService(db), attachments);
    destination = FakeDestination();
    now = DateTime(2026, 3, 10, 12);
    service = BackupService(exportService, prefs: prefs, destinationFactory: (_) => destination, now: () => now);
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  group('réglages', () {
    test('aller-retour, et saveStatus / saveConfig ne s\'écrasent pas', () async {
      final settings = BackupSettings(
        destination: BackupDestinationType.drive, frequency: BackupFrequency.daily, driveAccount: 'a@b.c',
        folderUri: 'content://x', folderName: 'Sauvegardes', lastSuccess: DateTime(2026, 1, 2, 3), lastError: 'boum', lastFingerprint: 'abc',
      );
      await settings.saveConfig(prefs);
      await settings.saveStatus(prefs);
      final loaded = await BackupSettings.load(prefs);
      expect((loaded.destination, loaded.frequency, loaded.driveAccount, loaded.folderName), (BackupDestinationType.drive, BackupFrequency.daily, 'a@b.c', 'Sauvegardes'));
      expect((loaded.lastSuccess, loaded.lastError, loaded.lastFingerprint), (DateTime(2026, 1, 2, 3), 'boum', 'abc'));

      // l'écran de réglages (config) change la fréquence pendant qu'une tâche de fond enregistre son état
      final screen = await BackupSettings.load(prefs);
      final background = await BackupSettings.load(prefs);
      background.lastSuccess = DateTime(2026, 2, 2);
      background.lastError = null;
      await background.saveStatus(prefs);
      screen.frequency = BackupFrequency.monthly;
      await screen.saveConfig(prefs);
      final merged = await BackupSettings.load(prefs);
      expect(merged.frequency, BackupFrequency.monthly);
      expect(merged.lastSuccess, DateTime(2026, 2, 2));
      expect(merged.lastError, isNull);
    });

    test('valeurs inconnues ou absentes : réglages par défaut', () async {
      await prefs.setString('backup_destination', 'nimportequoi');
      final loaded = await BackupSettings.load(prefs);
      expect(loaded.destination, BackupDestinationType.none);
      expect(loaded.frequency, BackupFrequency.off);
      expect(loaded.isConfigured, false);
    });
  });

  group('échéance', () {
    BackupSettings s({BackupFrequency f = BackupFrequency.weekly, BackupDestinationType d = BackupDestinationType.folder, DateTime? ok, DateTime? attempt, String? error}) =>
        BackupSettings(destination: d, frequency: f, lastSuccess: ok, lastAttempt: attempt, lastError: error);

    test('due seulement si configurée, fréquence active et délai écoulé', () {
      expect(BackupService.isDue(s(d: BackupDestinationType.none), now), false);
      expect(BackupService.isDue(s(f: BackupFrequency.off), now), false);
      expect(BackupService.isDue(s(), now), true); // jamais sauvegardé
      expect(BackupService.isDue(s(ok: now.subtract(const Duration(days: 3))), now), false);
      expect(BackupService.isDue(s(ok: now.subtract(const Duration(days: 7))), now), true);
      expect(BackupService.isDue(s(f: BackupFrequency.daily, ok: now.subtract(const Duration(hours: 23))), now), true); // tolérance de 2 h
      expect(BackupService.isDue(s(f: BackupFrequency.daily, ok: now.subtract(const Duration(hours: 10))), now), false);
      expect(BackupService.isDue(s(f: BackupFrequency.monthly, ok: now.subtract(const Duration(days: 29, hours: 23))), now), true);
      expect(BackupService.isDue(s(f: BackupFrequency.monthly, ok: now.subtract(const Duration(days: 29))), now), false);
    });

    test('après un échec : pas de nouvelle tentative avant 1 h', () {
      expect(BackupService.isDue(s(error: 'x', attempt: now.subtract(const Duration(minutes: 20))), now), false);
      expect(BackupService.isDue(s(error: 'x', attempt: now.subtract(const Duration(hours: 2))), now), true);
    });
  });

  group('sauvegarde', () {
    test('non configurée : rien n\'est fait', () async {
      expect((await service.runBackup()).outcome, BackupOutcome.notConfigured);
      expect(destination.uploads, 0);
    });

    test('envoi : nom daté, archive valide, état enregistré', () async {
      await configure();
      await addMaintenance('Vidange');
      final result = await service.runBackup();
      expect(result.outcome, BackupOutcome.uploaded);
      expect(destination.files.keys.single, 'car_manager_backup_20260310_120000.zip');
      final zip = ZipDecoder().decodeBytes(destination.files.values.single);
      expect(zip.findFile('data.json'), isNotNull);

      final settings = await BackupSettings.load(prefs);
      expect(settings.lastSuccess, now);
      expect(settings.lastError, isNull);
      expect(settings.lastFingerprint, isNotNull);
    });

    test('rien n\'a changé : pas de nouvel envoi ; force : envoie quand même', () async {
      await configure();
      await service.runBackup();
      now = now.add(const Duration(days: 8));
      final again = await service.runBackup();
      expect(again.outcome, BackupOutcome.unchanged);
      expect(destination.uploads, 1);
      expect((await BackupSettings.load(prefs)).lastSuccess, now); // « vérifié » : la prochaine échéance repart de là

      expect((await service.runBackup(force: true)).outcome, BackupOutcome.uploaded);
      expect(destination.uploads, 2);
    });

    test('données modifiées : nouvel envoi ; sauvegarde supprimée de la destination : renvoyée', () async {
      await configure();
      await service.runBackup();
      await addMaintenance('Freins');
      now = now.add(const Duration(hours: 1));
      expect((await service.runBackup()).outcome, BackupOutcome.uploaded);
      expect(destination.uploads, 2);

      destination.files.clear();
      destination.dates.clear();
      now = now.add(const Duration(hours: 1));
      expect((await service.runBackup()).outcome, BackupOutcome.uploaded); // même données mais plus rien en ligne
      expect(destination.files, hasLength(1));
    });

    test('rotation : seules les 5 plus récentes sont conservées', () async {
      await configure();
      for (int i = 0; i < 7; i++) {
        now = now.add(const Duration(days: 1));
        await service.runBackup(force: true);
      }
      expect(destination.files, hasLength(BackupService.keepCount));
      expect(destination.files.keys, contains('car_manager_backup_20260317_120000.zip')); // la dernière
      expect(destination.files.keys, isNot(contains('car_manager_backup_20260311_120000.zip'))); // la plus ancienne
    });

    test('même empreinte pour des données identiques, différente après modification', () async {
      final a = await exportService.buildExportBundle();
      final b = await exportService.buildExportBundle();
      expect(a.fingerprint, b.fingerprint);
      await addMaintenance('X');
      expect((await exportService.buildExportBundle()).fingerprint, isNot(a.fingerprint));
    });

    test('erreurs : message enregistré, résultat adapté, jamais d\'exception', () async {
      await configure();

      destination.failWith = const BackupException('Espace Google Drive insuffisant');
      var result = await service.runBackup();
      expect((result.outcome, result.message), (BackupOutcome.failed, 'Espace Google Drive insuffisant'));
      expect((await BackupSettings.load(prefs)).lastError, 'Espace Google Drive insuffisant');
      expect((await BackupSettings.load(prefs)).lastSuccess, isNull);

      destination.failWith = const BackupAuthRequired('Reconnexion nécessaire');
      result = await service.runBackup();
      expect(result.outcome, BackupOutcome.authRequired);

      destination.failWith = const SocketException('no route');
      result = await service.runBackup();
      expect((result.outcome, result.message), (BackupOutcome.failed, 'Pas de connexion internet'));

      destination.failWith = StateError('bug');
      result = await service.runBackup();
      expect(result.outcome, BackupOutcome.failed);
      expect(result.message, contains('Erreur inattendue'));

      destination.failWith = null;
      expect((await service.runBackup()).outcome, BackupOutcome.uploaded);
      expect((await BackupSettings.load(prefs)).lastError, isNull); // l'erreur disparaît après un succès
    });

    test('runIfDue : ne fait rien si pas due, sauvegarde si due', () async {
      await configure();
      expect((await service.runIfDue())?.outcome, BackupOutcome.uploaded);
      now = now.add(const Duration(days: 2));
      expect(await service.runIfDue(), isNull);
      now = now.add(const Duration(days: 6));
      expect((await service.runIfDue())?.ok, true);
    });
  });

  group('restauration (remplacer tout)', () {
    late AppDatabase db2;
    late AttachmentService attachments2;
    late CarProvider provider2;

    setUp(() {
      db2 = AppDatabase(NativeDatabase.memory());
      attachments2 = AttachmentService(db2, baseDir: Directory('${tmp.path}/store2'));
      final exporter2 = ExportService(db2, CarService(db2), attachments2);
      provider2 = CarProvider(db2, CarService(db2), attachmentService: attachments2, backupService: BackupService(exporter2, prefs: prefs, destinationFactory: (_) => destination, now: () => now));
    });
    tearDown(() => db2.close());

    Future<File> source(String name, List<int> content) async {
      final f = File('${tmp.path}/src_$name');
      await f.writeAsBytes(content);
      return f;
    }

    test('les données actuelles sont remplacées, y compris pièces jointes, assurances et rappels', () async {
      // base source : une voiture, un entretien avec pièce jointe
      await addMaintenance('Vidange');
      final txId = (await db.select(db.maintenances).get()).single.transactionId;
      final f = await source('a.pdf', [1, 2, 3]);
      await attachments.addFile(PendingAttachment(sourcePath: f.path, fileName: 'a.pdf', size: 3), transactionId: txId);
      await configure();
      await service.runBackup();
      final entry = (await destination.list()).single;

      // base cible : d'autres données, avec pièce jointe, assurance et rappel
      final carB = await db2.into(db2.cars).insert(CarsCompanion.insert(brand: 'Autre', licensePlate: 'ZZ-999-ZZ', fuelCapacity: 40, fuelType: 'essence'));
      final insB = await db2.into(db2.insurance).insert(InsuranceCompanion.insert(carId: carB, firstPayment: DateTime(2030), active: true, price: 5));
      final txB = await db2.into(db2.transactions).insert(TransactionsCompanion(carId: Value(carB), date: Value(DateTime(2025, 5, 5)), price: const Value(99), category: const Value('maintenance')));
      await db2.into(db2.maintenances).insert(MaintenancesCompanion(transactionId: Value(txB), type: const Value('Ancien')));
      final oldAtt = await attachments2.addFile(PendingAttachment(sourcePath: (await source('old.pdf', [9])).path, fileName: 'old.pdf', size: 1), transactionId: txB);
      await provider2.setInsuranceReminder(insB, DateTime(2031));
      await db2.into(db2.metadatas).insertOnConflictUpdate(MetadatasCompanion(key: const Value('insuranceLastCheck'), dateValue1: Value(DateTime(2026))));
      final oldFile = (await attachments2.fileOf(oldAtt))!;

      final result = await provider2.restoreFromBackup(entry);

      expect(result.replacedInsuranceIds, [insB]);
      final cars = await db2.select(db2.cars).get();
      expect(cars.map((c) => c.brand), ['Opel']); // l'ancienne voiture a disparu
      expect((await db2.select(db2.maintenances).get()).map((m) => m.type), ['Vidange']);
      expect(await db2.select(db2.insurance).get(), isEmpty);
      expect(await db2.select(db2.metadatas).get(), isEmpty); // rappels et dernier contrôle effacés
      expect(provider2.cars.map((c) => c.brand), ['Opel']); // l'UI est rechargée

      final restored = await db2.select(db2.attachments).get();
      expect(restored.single.fileName, 'a.pdf');
      expect(await (await attachments2.fileOf(restored.single))!.readAsBytes(), [1, 2, 3]);
      expect(oldFile.existsSync(), false); // le fichier de l'ancienne pièce jointe est supprimé
      expect(await (await attachments2.directory).list().length, 1);
    });

    test('fichier défectueux en cours d\'import : rien n\'est perdu (transaction annulée)', () async {
      final carB = await db2.into(db2.cars).insert(CarsCompanion.insert(brand: 'Gardée', licensePlate: 'KK-111-KK', fuelCapacity: 40, fuelType: 'essence'));
      final txB = await db2.into(db2.transactions).insert(TransactionsCompanion(carId: Value(carB), date: Value(DateTime(2025, 5, 5)), price: const Value(1), category: const Value('maintenance')));
      final keptFile = await attachments2.addFile(PendingAttachment(sourcePath: (await source('keep.pdf', [7])).path, fileName: 'keep.pdf', size: 1), transactionId: txB);

      // JSON lisible mais dont une transaction viole une contrainte (catégorie trop longue) : échec APRÈS la suppression des données
      await addMaintenance('X');
      final good = jsonDecode(utf8.decode(ZipDecoder().decodeBytes((await exportService.buildExportBundle()).bytes).findFile('data.json')!.readBytes()!)) as Map<String, dynamic>;
      (good['transactions'] as List).first['transaction']['category'] = 'x' * 40;
      final bad = Uint8List.fromList(utf8.encode(jsonEncode(good)));

      await expectLater(provider2.exportService.importFromBytes(bad, replaceExisting: true), throwsA(anything));

      expect((await db2.select(db2.cars).get()).map((c) => c.brand), ['Gardée']);
      expect(await db2.select(db2.transactions).get(), hasLength(1));
      expect((await attachments2.fileOf(keptFile)), isNotNull); // l'ancien fichier est toujours là
    });

    test('archive invalide : erreur, données intactes', () async {
      await db2.into(db2.cars).insert(CarsCompanion.insert(brand: 'Gardée', licensePlate: 'KK-111-KK', fuelCapacity: 40, fuelType: 'essence'));
      await expectLater(provider2.exportService.importFromBytes(Uint8List.fromList([1, 2, 3, 4, 5, 6]), replaceExisting: true), throwsA(anything));
      expect(await db2.select(db2.cars).get(), hasLength(1));
    });

    test('l\'import simple, lui, ajoute toujours aux données existantes', () async {
      final bytes = (await exportService.buildExportBundle()).bytes;
      await provider2.exportService.importFromBytes(bytes);
      await provider2.exportService.importFromBytes(bytes);
      expect(await db2.select(db2.cars).get(), hasLength(2));
    });
  });

  group('Google Drive (API REST)', () {
    // Faux Drive : fichiers en mémoire, jeton accepté configurable
    late Map<String, ({String name, Uint8List bytes, String created})> remote;
    late List<http.Request> requests;
      late String validToken;
    late String currentToken;
    late int nextId;

    DriveBackupDestination driveWith(MockClientHandler handler) => DriveBackupDestination(
          ({required bool interactive}) async {
            return currentToken;
          },
          client: MockClient((request) {
            requests.add(request);
            return handler(request);
          }),
        );

    MockClientHandler fakeDrive({int pageSize = 100}) {
      return (request) async {
        if (request.headers['Authorization'] != 'Bearer $validToken') {
          return http.Response(jsonEncode({'error': {'code': 401, 'message': 'Invalid Credentials'}}), 401);
        }
        final path = request.url.path;
        if (request.method == 'POST' && path == '/upload/drive/v3/files') {
          expect(request.url.queryParameters['uploadType'], 'resumable');
          final meta = jsonDecode(request.body) as Map<String, dynamic>;
          expect(meta['parents'], ['appDataFolder']); // jamais le reste du Drive
          final id = 'f${nextId++}';
          remote[id] = (name: meta['name'] as String, bytes: Uint8List(0), created: '2026-01-0${nextId}T10:00:00.000Z');
          return http.Response('', 200, headers: {'location': 'https://upload.test/session/$id'});
        }
        if (request.method == 'PUT' && request.url.host == 'upload.test') {
          final id = request.url.pathSegments.last;
          remote[id] = (name: remote[id]!.name, bytes: request.bodyBytes, created: remote[id]!.created);
          return http.Response(jsonEncode({'id': id}), 200);
        }
        if (request.method == 'GET' && path == '/drive/v3/files') {
          expect(request.url.queryParameters['spaces'], 'appDataFolder');
          final all = remote.entries.toList();
          final start = int.tryParse(request.url.queryParameters['pageToken'] ?? '0')!;
          final page = all.skip(start).take(pageSize).toList();
          return http.Response(
            jsonEncode({
              if (start + pageSize < all.length) 'nextPageToken': '${start + pageSize}',
              'files': [for (final e in page) {'id': e.key, 'name': e.value.name, 'size': '${e.value.bytes.length}', 'createdTime': e.value.created}],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.method == 'GET' && path.startsWith('/drive/v3/files/')) {
          final id = path.split('/').last;
          if (!remote.containsKey(id)) return http.Response('{"error":{"code":404,"message":"File not found"}}', 404);
          return http.Response.bytes(remote[id]!.bytes, 200);
        }
        if (request.method == 'DELETE') {
          remote.remove(path.split('/').last);
          return http.Response('', 204);
        }
        return http.Response('?', 500);
      };
    }

    setUp(() {
      remote = {};
      requests = [];
      validToken = 'good';
      currentToken = 'good';
      nextId = 1;
    });

    test('envoi, liste, téléchargement, suppression', () async {
      final drive = driveWith(fakeDrive());
      await drive.upload('car_manager_backup_20260101_100000.zip', Uint8List.fromList([1, 2, 3]));
      await drive.upload('car_manager_backup_20260102_100000.zip', Uint8List.fromList([4, 5]));
      remote['autre'] = (name: 'sans_rapport.txt', bytes: Uint8List(1), created: '2026-01-09T10:00:00.000Z'); // ignoré

      final entries = await drive.list();
      expect(entries.map((e) => e.name), ['car_manager_backup_20260102_100000.zip', 'car_manager_backup_20260101_100000.zip']); // récente d'abord
      expect(entries.first.size, 2);
      expect(await drive.download(entries.last), [1, 2, 3]);

      await drive.delete(entries.first);
      expect((await drive.list()).map((e) => e.name), ['car_manager_backup_20260101_100000.zip']);

      final upload = requests.firstWhere((r) => r.method == 'POST');
      expect(upload.headers['X-Upload-Content-Length'], '3');
    });

    test('liste paginée', () async {
      final drive = driveWith(fakeDrive(pageSize: 2));
      for (int i = 1; i <= 5; i++) {
        await drive.upload('car_manager_backup_2026010${i}_100000.zip', Uint8List.fromList([i]));
      }
      expect(await drive.list(), hasLength(5));
    });

    test('jeton expiré (401) : renouvelé une fois puis la requête réussit', () async {
      // le fournisseur renvoie d'abord un jeton périmé, puis un bon (après invalidation)
      final tokens = ['expired', 'good'];
      final retrying = DriveBackupDestination(
        ({required bool interactive}) async => tokens.isEmpty ? 'good' : tokens.removeAt(0),
        client: MockClient(fakeDrive()),
      );
      expect(await retrying.list(), isEmpty);
      expect(tokens, isEmpty);
    });

    test('jeton toujours refusé ou absent : reconnexion demandée', () async {
      final refused = driveWith(fakeDrive());
      currentToken = 'revoked';
      await expectLater(refused.list(), throwsA(isA<BackupAuthRequired>()));

      final noToken = DriveBackupDestination(({required bool interactive}) async => null, client: MockClient(fakeDrive()));
      await expectLater(noToken.list(), throwsA(isA<BackupAuthRequired>()));
    });

    test('quota dépassé, accès refusé, erreur serveur : messages lisibles', () async {
      DriveBackupDestination failing(int status, Map<String, dynamic> body) =>
          driveWith((_) async => http.Response(jsonEncode(body), status));

      await expectLater(
        failing(403, {'error': {'code': 403, 'message': 'quota', 'errors': [{'reason': 'storageQuotaExceeded'}]}}).list(),
        throwsA(isA<BackupException>().having((e) => e.message, 'message', 'Espace Google Drive insuffisant')),
      );
      await expectLater(failing(403, {'error': {'message': 'insufficientPermissions'}}).list(), throwsA(isA<BackupAuthRequired>()));
      await expectLater(
        failing(500, {'error': {'message': 'backendError'}}).list(),
        throwsA(isA<BackupException>().having((e) => e.message, 'message', contains('500'))),
      );
      await expectLater(driveWith((_) async => http.Response('<html>', 502)).list(), throwsA(isA<BackupException>()));
    });

    test('adresse du compte : lue, ou null en cas d\'erreur', () async {
      final ok = driveWith((_) async => http.Response(jsonEncode({'user': {'emailAddress': 'test@example.com'}}), 200));
      expect(await ok.accountEmail(), 'test@example.com');
      expect(await driveWith((_) async => http.Response('{}', 500)).accountEmail(), isNull);
    });

    test('sauvegarde complète vers le faux Drive puis restauration', () async {
      await addMaintenance('Vidange');
      final drive = driveWith(fakeDrive());
      final svc = BackupService(exportService, prefs: prefs, destinationFactory: (_) => drive, now: () => now);
      await configure(type: BackupDestinationType.drive);
      expect((await svc.runBackup()).outcome, BackupOutcome.uploaded);
      expect(remote.values.single.bytes, isNotEmpty);

      final bytes = await svc.download((await svc.list()).single);
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      final importer = ExportService(other, CarService(other), AttachmentService(other, baseDir: Directory('${tmp.path}/store3')));
      final result = await importer.importFromBytes(bytes, replaceExisting: true);
      expect(result.cars, 1);
      expect((await other.select(other.maintenances).get()).single.type, 'Vidange');
    });
  });
}
