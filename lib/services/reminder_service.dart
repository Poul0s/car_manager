import 'dart:io';
import 'dart:math';

import 'package:car_manager/database.dart';
import 'package:car_manager/notifications.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

class VehicleWithMileage {
  final Car car;
  final int? maxMileage;

  const VehicleWithMileage(this.car, this.maxMileage);
}

/// Android transmet le nom de la tâche ('checkReminders'), iOS son identifiant ('fr.psalame.car_manager.checkReminders',
/// ou '...checkRemindersOneOff' pour les tâches de test) : on ramène les deux au nom de la tâche.
String backgroundTaskKind(String task) => task.replaceFirst('fr.psalame.car_manager.', '').replaceFirst(RegExp(r'OneOff$'), '');

/// Rappels d'entretien : envoie une notification pour chaque entretien proche ou dépassé (date ou kilométrage).
///
/// Tourne en tâche de fond (Android : tous les jours ; iOS : quand le système l'autorise) et, sur iOS, aussi à l'ouverture
/// de l'application ([checkRemindersOncePerDay]), car iOS ne garantit aucune exécution en arrière-plan.
/// Renvoie false en cas d'échec (la tâche de fond sera relancée).
Future<bool> checkMaintenanceReminders() async {
  final db = AppDatabase();
  try {
    final bool calcForNextDay = (!kDebugMode && DateTime.now().hour >= 22);
    List<Map<String, dynamic>> delayedNotifications = [];
    FlutterLocalNotificationsPlugin? notificationsPlugin;

    final rawVehicles = await (db.select(db.cars).join([
      leftOuterJoin(
        db.transactions,
        db.transactions.carId.equalsExp(db.cars.id),
        useColumns: false
      )
    ])
    ..addColumns([db.transactions.kilometers.max()])
    ..groupBy([db.cars.id])).get();

    final vehicles = rawVehicles.map((row) {
      final car = row.readTable(db.cars);
      final maxMileage = row.read(db.transactions.kilometers.max());
      return VehicleWithMileage(car, maxMileage);
    }).toList();

    for (final vehicle in vehicles) {
      if (vehicle.maxMileage != null) {

        final maintenanceByType = await (db.select(db.maintenances).join([
          innerJoin(db.transactions, db.transactions.id.equalsExp(db.maintenances.transactionId))
        ])..where(db.transactions.carId.equalsExp(Constant(vehicle.car.id)))..orderBy([OrderingTerm.desc(db.transactions.kilometers), OrderingTerm.desc(db.transactions.date)])..groupBy([db.maintenances.type])).get();

        DateTime now = DateUtils.dateOnly(DateTime.now());
        if (calcForNextDay) {
          now = now.add(const Duration(days: 1));
        }

        for (final row in maintenanceByType) {
          final maintenance = row.readTable(db.maintenances);

          int priority = 0;
          int? daysUntilDue;
          int? mileageUntilDue;

          if (maintenance.nextReminderDate != null) {
            daysUntilDue = maintenance.nextReminderDate!.difference(now).inDays;
            if (daysUntilDue < 0) {
              priority = 3;
            } else if (daysUntilDue <= 7) {
              priority = 2;
            } else if (daysUntilDue <= 30) {
              priority = 1;
            } else {
              daysUntilDue = null;
            }
          }

          if (maintenance.nextReminderMileage != null) {
            mileageUntilDue = maintenance.nextReminderMileage! - vehicle.maxMileage!;
            if (mileageUntilDue < 0) {
              priority = max(priority, 3);
            } else if (mileageUntilDue <= 500) {
              priority = max(priority, 2);
            } else if (mileageUntilDue <= 2000) {
              priority = max(priority, 1);
            } else {
              mileageUntilDue = null;
            }
          }

          if (priority > 0) {
            final notificationMsg = "L'entretien ${maintenance.type} pour votre ${vehicle.car.brand} ${vehicle.car.model} (${vehicle.car.licensePlate}) doit être effectué dans ${daysUntilDue != null ? '$daysUntilDue jours' : ''}${(daysUntilDue != null && mileageUntilDue != null) ? ' ou ' : ''}${mileageUntilDue != null ? '$mileageUntilDue km' : ''}.";
            if (kDebugMode) {
              print('Reminder: $notificationMsg (send next day: $calcForNextDay)');
            }

            final idOfTransacType = notificationIdFromType(maintenance.type, vehicle.car.id); // todo

            if (calcForNextDay) {
              delayedNotifications.add({'message': notificationMsg, 'id': idOfTransacType});
            } else {
              notificationsPlugin ??= await initLocalNotifications();
              await sendNotification(notificationsPlugin, notificationMsg, idOfTransacType);
            }
          }
        }
      }
    }
    if (delayedNotifications.isNotEmpty) {
      // notifications reportées à 8h le lendemain
      if (Platform.isIOS) {
        // iOS ignore le délai d'une tâche de fond : la notification est programmée directement auprès du système
        final plugin = notificationsPlugin ?? await initLocalNotifications();
        final today = DateTime.now();
        final tomorrow8am = DateTime(today.year, today.month, today.day + 1, 8);
        for (final notification in delayedNotifications) {
          await scheduleNotificationAt(plugin, notification['message'] as String, notification['id'] as int, tomorrow8am);
        }
      } else {
        Workmanager().registerOneOffTask(
          'fr.psalame.car_manager.sendNotification',
          'sendNotification',
          inputData: {'notificationList': delayedNotifications},
          initialDelay: Duration(hours: 8 + (24 - DateTime.now().hour))
        );
      }
    }
    return true;
  } catch (e) {
    return false;
  } finally {
    db.close();
  }
}

/// iOS : vérifie les rappels à l'ouverture de l'application, au plus une fois par jour
/// (la tâche de fond d'iOS est facultative et peut ne jamais s'exécuter).
Future<void> checkRemindersOncePerDay() async {
  if (!Platform.isIOS) return;
  final prefs = await SharedPreferences.getInstance();
  final today = DateUtils.dateOnly(DateTime.now()).toIso8601String();
  if (prefs.getString('last_reminder_check') == today) return;
  if (await checkMaintenanceReminders()) {
    await prefs.setString('last_reminder_check', today);
  }
}
