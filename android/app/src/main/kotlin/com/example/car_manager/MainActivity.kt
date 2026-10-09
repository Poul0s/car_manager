package fr.psalame.car_manager

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Liste / lancement des applications installées (application de déclaration de sinistre d'une assurance)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fr.psalame.car_manager/apps")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getLaunchableApps" -> {
                        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
                        val apps = packageManager.queryIntentActivities(intent, 0)
                            .filter { it.activityInfo.packageName != packageName }
                            .map {
                                mapOf(
                                    "name" to it.loadLabel(packageManager).toString(),
                                    "package" to it.activityInfo.packageName
                                )
                            }
                            .distinctBy { it["package"] }
                            .sortedBy { (it["name"] as String).lowercase() }
                        result.success(apps)
                    }
                    "launchApp" -> {
                        val pkg = call.argument<String>("package")
                        val launchIntent = if (pkg == null) null else packageManager.getLaunchIntentForPackage(pkg)
                        if (launchIntent == null) {
                            result.success(false)
                        } else {
                            launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(launchIntent)
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
