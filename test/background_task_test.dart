import 'package:car_manager/services/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android : le nom de la tâche est utilisé tel quel', () {
    for (final name in ['checkReminders', 'autoBackup', 'autoBackupNow', 'sendNotification']) {
      expect(backgroundTaskKind(name), name);
    }
  });

  test('iOS : l\'identifiant de la tâche est ramené à son nom', () {
    expect(backgroundTaskKind('fr.psalame.car_manager.checkReminders'), 'checkReminders');
    expect(backgroundTaskKind('fr.psalame.car_manager.autoBackup'), 'autoBackup');
    expect(backgroundTaskKind('fr.psalame.car_manager.autoBackupNowOneOff'), 'autoBackupNow');
    expect(backgroundTaskKind('fr.psalame.car_manager.checkRemindersOneOff'), 'checkReminders');
  });
}
