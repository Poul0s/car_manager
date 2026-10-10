
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

Future<FlutterLocalNotificationsPlugin> initLocalNotifications() async {
    final notifications = FlutterLocalNotificationsPlugin();
    
    const androidInit = AndroidInitializationSettings('ic_notification');
    // la permission est demandée au bon moment par askNotificationPermissions, pas à chaque initialisation
    // (qui a aussi lieu dans la tâche de fond, où aucune boîte de dialogue ne peut s'afficher)
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await notifications.initialize(settings: initSettings);
    return notifications;
}

Future<void> askNotificationPermissions(FlutterLocalNotificationsPlugin notificationsPlugin) async {
  if (!Platform.isAndroid && !Platform.isIOS) {
    return;
  }

  final sharedPref = await SharedPreferences.getInstance();
  final bool? alreadyRequested = sharedPref.getBool('notification_permissions_requested');

  if (alreadyRequested == null || alreadyRequested == false) {
    if (Platform.isIOS) {
      await notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true);
    } else {
      await notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    }
    await sharedPref.setBool('notification_permissions_requested', true);
  }
}

Future<void> sendNotification(FlutterLocalNotificationsPlugin notificationsPlugin, String message, int id) async {
  final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'reminders_channel',
      'Rappel d\'entretien',
      channelDescription: 'Envoie des rappels pour les entretiens à venir',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: false,
      onlyAlertOnce: true,
      styleInformation: BigTextStyleInformation(message)
    );
  
  final iOSPlatformChannelSpecifics = DarwinNotificationDetails();

  var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics);

  if (kDebugMode) {
    print("send notif $id with content $message");
  }
  await notificationsPlugin.show(
    id: id,
    title: 'Rappel d\'entretien',
    body: message,
    notificationDetails: platformChannelSpecifics,

  );
}

Future<void> cancelNotification(FlutterLocalNotificationsPlugin notificationsPlugin, int id) async {
  await notificationsPlugin.cancel(id: id);
}

int notificationIdFromType(String type, int carId) {
  final bytes = Uint8List.fromList(utf8.encode(type + carId.toString()));

  // Utilisation d'un hash de type DJB2 (très simple et rapide)
  int hash = 5381;
  for (int i = 0; i < bytes.length; i++) {
    hash = ((hash << 5) + hash + bytes[i]) & 0xFFFFFFFF;
  }

  // On garde un int positif
  return hash & 0x7FFFFFFF;
}



// identifiant propre à l'assurance (annulation possible sans connaître la voiture)
int _iosInsuranceNotificationId(int insuranceId) => notificationIdFromType('insurance_$insuranceId', 0);

String _insuranceReminderTaskName(int insuranceId) => 'fr.psalame.car_manager.insuranceReminder.$insuranceId';

/// iOS : une tâche de fond « one-off » démarre tout de suite (le délai est ignoré) et iOS ne réveille pas l'app à une
/// heure précise. Un rappel à date fixe est donc confié au système lui-même, sous forme de notification locale programmée.
Future<void> scheduleNotificationAt(FlutterLocalNotificationsPlugin notificationsPlugin, String message, int id, DateTime when) async {
  if (!when.isAfter(DateTime.now())) {
    await sendNotification(notificationsPlugin, message, id);
    return;
  }
  await notificationsPlugin.zonedSchedule(
    id: id,
    title: 'Rappel d\'entretien',
    body: message,
    // instant exact exprimé en UTC : inutile de connaître le fuseau horaire de l'appareil
    scheduledDate: tz.TZDateTime.from(when, tz.UTC),
    notificationDetails: const NotificationDetails(iOS: DarwinNotificationDetails()),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // ignoré sur iOS
  );
}

/// Programme la notification de rappel d'échéance d'une assurance à 9h le jour [date]
/// (immédiatement si ce créneau est déjà passé). Remplace un éventuel rappel précédent.
Future<void> scheduleInsuranceReminder(int insuranceId, int carId, DateTime date, String message) async {
  final target = DateTime(date.year, date.month, date.day, 9);
  if (Platform.isIOS) {
    final plugin = await initLocalNotifications();
    final id = _iosInsuranceNotificationId(insuranceId);
    await plugin.cancel(id: id); // remplace un rappel précédent
    await scheduleNotificationAt(plugin, message, id, target);
    return;
  }
  final delay = target.difference(DateTime.now());
  await Workmanager().registerOneOffTask(
    _insuranceReminderTaskName(insuranceId),
    'sendNotification',
    inputData: {
      'notificationList': [
        {'message': message, 'id': notificationIdFromType('insurance_$insuranceId', carId)}
      ]
    },
    initialDelay: delay.isNegative ? Duration.zero : delay,
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

Future<void> cancelInsuranceReminder(int insuranceId) async {
  if (Platform.isIOS) {
    final plugin = await initLocalNotifications();
    await plugin.cancel(id: _iosInsuranceNotificationId(insuranceId));
    return;
  }
  await Workmanager().cancelByUniqueName(_insuranceReminderTaskName(insuranceId));
}
