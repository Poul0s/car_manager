import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';

/// Sauvegardes dans un dossier choisi par l'utilisateur (Storage Access Framework Android).
/// Le dossier peut être n'importe où : stockage interne, carte SD, ou dossier synchronisé par une autre
/// application (Google Drive, Nextcloud, Syncthing...). L'accès est mémorisé, donc utilisable en tâche de fond.
class FolderBackupDestination implements BackupDestination {
  FolderBackupDestination(this.treeUri);

  final String treeUri;

  /// Le Storage Access Framework n'existe que sur Android : iOS n'a pas de dossier partagé accessible en tâche de fond.
  static bool get isSupported => Platform.isAndroid;

  final SafUtil _util = SafUtil();
  final SafStream _stream = SafStream();

  /// Dossier choisi par l'utilisateur ; null s'il annule.
  static Future<({String uri, String name})?> pick() async {
    final dir = await SafUtil().pickDirectory(writePermission: true, persistablePermission: true);
    return dir == null ? null : (uri: dir.uri, name: dir.name);
  }

  Future<void> _ensureAccessible() async {
    final ok = await _util.hasPersistedPermission(treeUri, checkRead: true, checkWrite: true);
    if (!ok) {
      throw const BackupAuthRequired('Accès au dossier de sauvegarde perdu : choisissez-le à nouveau');
    }
  }

  Future<File> _tempFile(String name) async {
    final dir = await getTemporaryDirectory();
    return File('${dir.path}/backup_tmp_$name');
  }

  @override
  Future<void> upload(String name, Uint8List bytes) async {
    await _ensureAccessible();
    final temp = await _tempFile(name);
    try {
      await temp.writeAsBytes(bytes, flush: true);
      await _stream.pasteLocalFile(temp.path, treeUri, name, 'application/zip', overwrite: true);
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException('Écriture impossible dans le dossier de sauvegarde ($e)');
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  @override
  Future<List<BackupEntry>> list() async {
    await _ensureAccessible();
    try {
      final children = await _util.list(treeUri);
      final entries = children
          .where((f) => !f.isDir && BackupDestination.isBackupFile(f.name))
          .map((f) => BackupEntry(
                id: f.uri,
                name: f.name,
                size: f.length,
                createdAt: DateTime.fromMillisecondsSinceEpoch(f.lastModified),
              ))
          .toList();
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } catch (e) {
      throw BackupException('Lecture impossible du dossier de sauvegarde ($e)');
    }
  }

  @override
  Future<Uint8List> download(BackupEntry entry) async {
    await _ensureAccessible();
    final temp = await _tempFile('restore_${DateTime.now().microsecondsSinceEpoch}');
    try {
      await _stream.copyToLocalFile(entry.id, temp.path);
      return await temp.readAsBytes();
    } catch (e) {
      throw BackupException('Lecture impossible de la sauvegarde ($e)');
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  @override
  Future<void> delete(BackupEntry entry) async {
    await _ensureAccessible();
    try {
      await _util.delete(entry.id, false);
    } catch (e) {
      throw BackupException('Suppression impossible ($e)');
    }
  }
}
