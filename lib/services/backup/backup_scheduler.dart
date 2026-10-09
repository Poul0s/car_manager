import 'package:car_manager/services/backup/backup_settings.dart';
import 'package:workmanager/workmanager.dart';

/// Programme (ou annule) la tâche de fond de sauvegarde automatique selon les réglages.
class BackupScheduler {
  static const String uniqueName = 'fr.psalame.car_manager.autoBackup';
  static const String taskName = 'autoBackup';

  static Future<void> apply(BackupSettings settings) async {
    final period = settings.frequency.period;
    if (!settings.isConfigured || period == null) {
      await Workmanager().cancelByUniqueName(uniqueName);
      return;
    }
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: period,
      // Drive ne peut rien envoyer sans réseau ; un dossier local n'en a pas besoin
      constraints: Constraints(
        networkType: settings.destination == BackupDestinationType.drive ? NetworkType.connected : NetworkType.notRequired,
      ),
      existingWorkPolicy: ExistingWorkPolicy.update,
    );
  }
}
