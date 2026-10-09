import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:car_manager/services/backup/backup_settings.dart';
import 'package:car_manager/services/backup/drive_destination.dart';
import 'package:car_manager/services/backup/folder_destination.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum BackupOutcome {
  uploaded, // nouvelle sauvegarde envoyée
  unchanged, // rien n'a changé depuis la dernière : rien envoyé
  notConfigured,
  authRequired, // l'utilisateur doit se reconnecter / choisir à nouveau le dossier
  failed, // erreur (réseau, quota...), une nouvelle tentative peut réussir
}

class BackupResult {
  final BackupOutcome outcome;
  final String? message;

  const BackupResult(this.outcome, [this.message]);

  bool get ok => outcome == BackupOutcome.uploaded || outcome == BackupOutcome.unchanged;
}

typedef DestinationFactory = BackupDestination Function(BackupSettings settings);

class BackupService {
  /// Nombre de sauvegardes conservées sur la destination : les plus anciennes sont supprimées après chaque envoi.
  static const int keepCount = 5;

  /// Délai minimal entre deux tentatives automatiques après un échec (évite de réessayer à chaque ouverture de l'app).
  static const Duration retryDelay = Duration(hours: 1);

  /// Tolérance sur l'échéance : la tâche de fond se déclenche « environ » à chaque période, parfois un peu avant.
  static const Duration dueGrace = Duration(hours: 2);

  BackupService(
    this._exportService, {
    SharedPreferencesAsync? prefs,
    DestinationFactory? destinationFactory,
    DateTime Function()? now,
  })  : _prefs = prefs ?? SharedPreferencesAsync(),
        _destinationFactory = destinationFactory ?? defaultDestination,
        _now = now ?? DateTime.now;

  final ExportService _exportService;
  final SharedPreferencesAsync _prefs;
  final DestinationFactory _destinationFactory;
  final DateTime Function() _now;

  static BackupDestination defaultDestination(BackupSettings settings) {
    switch (settings.destination) {
      case BackupDestinationType.drive:
        return DriveBackupDestination(DriveAuth.accessToken);
      case BackupDestinationType.folder:
        final uri = settings.folderUri;
        if (uri == null) throw const BackupAuthRequired('Aucun dossier de sauvegarde choisi');
        return FolderBackupDestination(uri);
      case BackupDestinationType.none:
        throw const BackupException('Aucune destination de sauvegarde configurée');
    }
  }

  Future<BackupSettings> loadSettings() => BackupSettings.load(_prefs);

  /// La sauvegarde automatique est-elle à faire ? (activée, destination configurée, délai écoulé depuis la dernière réussie)
  static bool isDue(BackupSettings settings, DateTime now) {
    final period = settings.frequency.period;
    if (!settings.isConfigured || period == null) return false;
    final lastAttempt = settings.lastAttempt;
    if (settings.lastError != null && lastAttempt != null && now.difference(lastAttempt) < retryDelay) return false;
    final lastSuccess = settings.lastSuccess;
    return lastSuccess == null || now.difference(lastSuccess) >= period - dueGrace;
  }

  /// Lance une sauvegarde si elle est due (appelé au démarrage de l'app et par la tâche de fond).
  /// Renvoie null si rien n'était à faire.
  Future<BackupResult?> runIfDue() async {
    final settings = await loadSettings();
    if (!isDue(settings, _now())) return null;
    return runBackup();
  }

  static String _describe(Object error) {
    if (error is SocketException || error is http.ClientException || error is TimeoutException) {
      return 'Pas de connexion internet';
    }
    return 'Erreur inattendue : $error';
  }

  /// Sauvegarde les données. Avec [force] : envoie même si rien n'a changé (bouton « Sauvegarder maintenant »).
  /// Ne lève jamais d'exception : le résultat dit ce qui s'est passé, et l'état est enregistré dans les réglages.
  Future<BackupResult> runBackup({bool force = false}) async {
    final settings = await loadSettings();
    if (!settings.isConfigured) return const BackupResult(BackupOutcome.notConfigured);

    settings.lastAttempt = _now();
    try {
      final destination = _destinationFactory(settings);
      final bundle = await _exportService.buildExportBundle();
      final existing = await destination.list();

      // mêmes données que la dernière sauvegarde, et celle-ci existe toujours sur la destination : rien à envoyer
      if (!force && settings.lastFingerprint == bundle.fingerprint && existing.isNotEmpty) {
        settings.lastSuccess = _now();
        settings.lastError = null;
        await settings.saveStatus(_prefs);
        return const BackupResult(BackupOutcome.unchanged);
      }

      final name = '${BackupDestination.filePrefix}${DateFormat('yyyyMMdd_HHmmss').format(_now())}${BackupDestination.fileExtension}';
      await destination.upload(name, bundle.bytes);

      // rotation : on ne garde que les [keepCount] plus récentes ; un échec ici n'invalide pas la sauvegarde
      try {
        final all = await destination.list();
        for (final old in all.skip(keepCount)) {
          await destination.delete(old);
        }
      } catch (_) {}

      settings.lastSuccess = _now();
      settings.lastFingerprint = bundle.fingerprint;
      settings.lastError = null;
      await settings.saveStatus(_prefs);
      return const BackupResult(BackupOutcome.uploaded);
    } on BackupAuthRequired catch (e) {
      settings.lastError = e.message;
      await settings.saveStatus(_prefs);
      return BackupResult(BackupOutcome.authRequired, e.message);
    } on BackupException catch (e) {
      settings.lastError = e.message;
      await settings.saveStatus(_prefs);
      return BackupResult(BackupOutcome.failed, e.message);
    } catch (e) {
      settings.lastError = _describe(e);
      await settings.saveStatus(_prefs);
      return BackupResult(BackupOutcome.failed, settings.lastError);
    }
  }

  Future<BackupDestination> _destination() async => _destinationFactory(await loadSettings());

  Future<List<BackupEntry>> list() async => (await _destination()).list();

  Future<Uint8List> download(BackupEntry entry) async => (await _destination()).download(entry);

  Future<void> delete(BackupEntry entry) async => (await _destination()).delete(entry);
}
