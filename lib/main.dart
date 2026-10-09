import 'dart:async';
import 'dart:math';

import 'package:car_manager/MainLayout.dart';
import 'package:car_manager/error_reporter.dart';
import 'package:car_manager/legal/app_licenses.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/notifications.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/backup/backup_scheduler.dart';
import 'package:car_manager/services/backup/backup_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';

class VehicleWithMileage {
  final Car car;
  final int? maxMileage;

  const VehicleWithMileage(this.car, this.maxMileage);
}

// flutter_local_notifications

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized(); // ensure Flutter is initialized for database access
    switch (task) {
      case 'sendNotification':
        final notificationsPlugin = await initLocalNotifications();
        for (final notification in inputData?['notificationList'] ?? []) {
          final message = notification['message'] ?? 'Rappel d\'entretien';
          final id = notification['id'] ?? notificationIdFromType(message, 0);
          await sendNotification(notificationsPlugin, message, id);
        }
      break;
      case 'autoBackup':
        final backupDb = AppDatabase();
        try {
          final service = BackupService(ExportService(backupDb, CarService(backupDb), AttachmentService(backupDb)));
          final result = await service.runIfDue();
          // seul un échec temporaire (réseau...) mérite une nouvelle tentative ; une reconnexion nécessaire se règle dans l'app
          return result == null || result.outcome != BackupOutcome.failed;
        } catch (_) {
          return false;
        } finally {
          await backupDb.close();
        }
      case 'autoBackupNow': // debug : même chemin que la tâche périodique, mais sans attendre l'échéance
        final nowDb = AppDatabase();
        try {
          final service = BackupService(ExportService(nowDb, CarService(nowDb), AttachmentService(nowDb)));
          final result = await service.runBackup(force: true);
          if (kDebugMode) print('autoBackupNow: ${result.outcome} ${result.message ?? ''}');
          return result.ok;
        } catch (_) {
          return false;
        } finally {
          await nowDb.close();
        }
      case 'checkReminders':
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
            // schedule notification for 8am the next day
            Workmanager().registerOneOffTask(
              'fr.psalame.car_manager.sendNotification',
              'sendNotification', 
              inputData: {'notificationList': delayedNotifications},
              initialDelay: Duration(hours: 8 + (24 - DateTime.now().hour))
            );
          }
          



        } catch (e) {
          return await Future.value(false);
        } finally {
          db.close();
        }
      break;
      default:
        if (kDebugMode) {
          print('Unknown task: $task');
        }
    }
    return Future.value(true);
  });
}


Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized(); // need it for database initialization
    installErrorReporting(); // une erreur non gérée est affichée à l'utilisateur au lieu d'échouer en silence
    registerAppLicenses(); // licence du code source et de l'icône, ajoutées à la page « Licences »
    await Workmanager().initialize(callbackDispatcher); // initialize the background task manager
    await Workmanager().registerPeriodicTask(
      'fr.psalame.car_manager.checkReminders', // unique name
      'checkReminders', // task name
      frequency: const Duration(hours: 24), // run every day
    );
    
    final db = AppDatabase(); // initialize the database
    final CarService carService = CarService(db);
    final notificationPlugin = await initLocalNotifications(); // initialize notifications
    
    await askNotificationPermissions(notificationPlugin); // ask for notification permissions if needed
    
    final carProvider = CarProvider(db, carService);

    runApp(
      MultiProvider(
        providers:[
          ChangeNotifierProvider.value(value: carProvider),
          Provider<FlutterLocalNotificationsPlugin>.value(value: notificationPlugin),
        ],
        child: const MyApp()
      )
    );
    unawaited(carProvider.checkInsuranceRefresh());
    unawaited(carProvider.checkFuelAllowanceRefresh()); // versements de prime essence du jour
    unawaited(carProvider.attachments.cleanupOrphans());
    unawaited(_startAutoBackup(carProvider)); // reprogramme la tâche et rattrape une sauvegarde en retard // fichiers sans ligne en base (suppression en cascade, import interrompu)
  }  catch (e) {
    print('Error during initialization: $e');
  }
}

Future<void> _startAutoBackup(CarProvider carProvider) async {
  try {
    await BackupScheduler.apply(await carProvider.backup.loadSettings());
    await carProvider.backup.runIfDue();
  } catch (e) {
    if (kDebugMode) print('Auto backup start error: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Manager',
      scaffoldMessengerKey: appMessengerKey,
      // L'application est en français : les composants standards (sélecteur de date, boutons, page des licences) aussi
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MainLayout(),
    );
  }
}


