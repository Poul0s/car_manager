import 'dart:async';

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
import 'package:car_manager/services/reminder_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';

// flutter_local_notifications

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized(); // ensure Flutter is initialized for database access
    switch (backgroundTaskKind(task)) {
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
        return checkMaintenanceReminders();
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
    unawaited(checkRemindersOncePerDay()); // iOS : la tâche de fond n'est pas garantie, on vérifie aussi à l'ouverture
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


