
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

Future<FlutterLocalNotificationsPlugin> initLocalNotifications() async {
    final notifications = FlutterLocalNotificationsPlugin();
    
    const androidInit = AndroidInitializationSettings('ic_notification');
    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await notifications.initialize(settings: initSettings);
    return notifications;
}

Future<void> askNotificationPermissions(FlutterLocalNotificationsPlugin notificationsPlugin) async {
  if (!Platform.isAndroid) {
    return;
  }

  final sharedPref = await SharedPreferences.getInstance();
  final bool? alreadyRequested = sharedPref.getBool('notification_permissions_requested');

  if (alreadyRequested == null || alreadyRequested == false) {

    await notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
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



String _insuranceReminderTaskName(int insuranceId) => 'fr.psalame.car_manager.insuranceReminder.$insuranceId';

/// Programme la notification de rappel d'échéance d'une assurance à 9h le jour [date]
/// (immédiatement si ce créneau est déjà passé). Remplace un éventuel rappel précédent.
Future<void> scheduleInsuranceReminder(int insuranceId, int carId, DateTime date, String message) async {
  final target = DateTime(date.year, date.month, date.day, 9);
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
  await Workmanager().cancelByUniqueName(_insuranceReminderTaskName(insuranceId));
}
