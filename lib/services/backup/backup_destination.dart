import 'dart:typed_data';

/// Une sauvegarde présente sur la destination (Drive ou dossier).
class BackupEntry {
  final String id; // identifiant propre à la destination (id Drive, URI du fichier)
  final String name;
  final int size;
  final DateTime createdAt;

  const BackupEntry({required this.id, required this.name, required this.size, required this.createdAt});
}

/// Erreur lisible par l'utilisateur (réseau, quota, dossier introuvable...).
class BackupException implements Exception {
  final String message;

  const BackupException(this.message);

  @override
  String toString() => message;
}

/// L'utilisateur doit se reconnecter / reconfigurer la destination (accès Google révoqué, dossier retiré...).
/// Inutile de réessayer automatiquement : seule une action de sa part règle le problème.
class BackupAuthRequired extends BackupException {
  const BackupAuthRequired(super.message);
}

abstract class BackupDestination {
  /// Préfixe et extension des fichiers de sauvegarde : le reste du contenu de la destination est ignoré.
  static const String filePrefix = 'car_manager_backup_';
  static const String fileExtension = '.zip';

  static bool isBackupFile(String name) => name.startsWith(filePrefix) && name.endsWith(fileExtension);

  Future<void> upload(String name, Uint8List bytes);

  /// Sauvegardes présentes, de la plus récente à la plus ancienne.
  Future<List<BackupEntry>> list();

  Future<Uint8List> download(BackupEntry entry);

  Future<void> delete(BackupEntry entry);
}
