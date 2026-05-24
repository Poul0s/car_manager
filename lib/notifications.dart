
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

