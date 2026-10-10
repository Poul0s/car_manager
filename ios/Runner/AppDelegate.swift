import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  // Identifiants des tâches de fond : doivent figurer dans BGTaskSchedulerPermittedIdentifiers (Info.plist)
  // et correspondre aux noms uniques utilisés côté Dart (main.dart, backup_scheduler.dart).
  private static let remindersTask = "fr.psalame.car_manager.checkReminders"
  private static let autoBackupTask = "fr.psalame.car_manager.autoBackup"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // les notifications s'affichent aussi quand l'application est au premier plan
    UNUserNotificationCenter.current().delegate = self

    // moteur Flutter lancé par iOS en arrière-plan : il doit disposer des mêmes plugins que l'application
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // sur iOS la fréquence se règle ici (celle donnée côté Dart est ignorée) ; iOS la traite comme un minimum et
    // choisit le moment réel selon les habitudes d'usage. L'application rattrape de toute façon à l'ouverture.
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: AppDelegate.remindersTask, frequency: NSNumber(value: 12 * 60 * 60))
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: AppDelegate.autoBackupTask, frequency: NSNumber(value: 6 * 60 * 60))

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
