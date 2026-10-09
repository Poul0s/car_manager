import 'package:shared_preferences/shared_preferences.dart';

enum BackupDestinationType { none, drive, folder }

enum BackupFrequency {
  off('Désactivée', null),
  daily('Tous les jours', Duration(days: 1)),
  weekly('Toutes les semaines', Duration(days: 7)),
  monthly('Tous les mois', Duration(days: 30));

  const BackupFrequency(this.label, this.period);

  final String label;
  final Duration? period;
}

/// Réglages de la sauvegarde automatique.
///
/// Stockés avec SharedPreferencesAsync (et non SharedPreferences) : la tâche de fond tourne dans un autre isolate
/// et doit toujours lire la valeur réellement enregistrée par l'écran de réglages, pas un cache.
class BackupSettings {
  BackupSettings({
    this.destination = BackupDestinationType.none,
    this.frequency = BackupFrequency.off,
    this.folderUri,
    this.folderName,
    this.driveAccount,
    this.lastSuccess,
    this.lastAttempt,
    this.lastError,
    this.lastFingerprint,
  });

  BackupDestinationType destination;
  BackupFrequency frequency;
  String? folderUri; // dossier choisi (URI SAF persistante)
  String? folderName;
  String? driveAccount; // adresse du compte Google connecté, pour l'affichage
  DateTime? lastSuccess;
  DateTime? lastAttempt;
  String? lastError; // null si la dernière tentative a réussi
  String? lastFingerprint; // empreinte des données de la dernière sauvegarde envoyée

  bool get isConfigured => destination != BackupDestinationType.none;

  static const _kDestination = 'backup_destination';
  static const _kFrequency = 'backup_frequency';
  static const _kFolderUri = 'backup_folder_uri';
  static const _kFolderName = 'backup_folder_name';
  static const _kDriveAccount = 'backup_drive_account';
  static const _kLastSuccess = 'backup_last_success';
  static const _kLastAttempt = 'backup_last_attempt';
  static const _kLastError = 'backup_last_error';
  static const _kLastFingerprint = 'backup_last_fingerprint';

  static T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  static DateTime? _date(int? millis) => millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);

  static Future<BackupSettings> load([SharedPreferencesAsync? prefs]) async {
    final p = prefs ?? SharedPreferencesAsync();
    return BackupSettings(
      destination: _enumByName(BackupDestinationType.values, await p.getString(_kDestination), BackupDestinationType.none),
      frequency: _enumByName(BackupFrequency.values, await p.getString(_kFrequency), BackupFrequency.off),
      folderUri: await p.getString(_kFolderUri),
      folderName: await p.getString(_kFolderName),
      driveAccount: await p.getString(_kDriveAccount),
      lastSuccess: _date(await p.getInt(_kLastSuccess)),
      lastAttempt: _date(await p.getInt(_kLastAttempt)),
      lastError: await p.getString(_kLastError),
      lastFingerprint: await p.getString(_kLastFingerprint),
    );
  }

  Future<void> _put(SharedPreferencesAsync p, String key, Object? value) async {
    if (value == null) {
      await p.remove(key);
    } else if (value is String) {
      await p.setString(key, value);
    } else if (value is int) {
      await p.setInt(key, value);
    }
  }

  /// Enregistre uniquement la configuration (destination, fréquence...), jamais l'état de la dernière sauvegarde :
  /// une sauvegarde en cours dans la tâche de fond ne doit pas être écrasée par un écran de réglages ouvert avant elle.
  Future<void> saveConfig([SharedPreferencesAsync? prefs]) async {
    final p = prefs ?? SharedPreferencesAsync();
    await _put(p, _kDestination, destination.name);
    await _put(p, _kFrequency, frequency.name);
    await _put(p, _kFolderUri, folderUri);
    await _put(p, _kFolderName, folderName);
    await _put(p, _kDriveAccount, driveAccount);
  }

  /// Enregistre uniquement l'état de la dernière sauvegarde (voir [saveConfig]).
  Future<void> saveStatus([SharedPreferencesAsync? prefs]) async {
    final p = prefs ?? SharedPreferencesAsync();
    await _put(p, _kLastSuccess, lastSuccess?.millisecondsSinceEpoch);
    await _put(p, _kLastAttempt, lastAttempt?.millisecondsSinceEpoch);
    await _put(p, _kLastError, lastError);
    await _put(p, _kLastFingerprint, lastFingerprint);
  }
}
