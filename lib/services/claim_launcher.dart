import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class InstalledApp {
  final String name;
  final String package;

  const InstalledApp({required this.name, required this.package});
}

/// Ouverture des moyens de déclaration de sinistre configurés sur une assurance :
/// application installée (pont natif Android) et lien web.
class ClaimLauncher {
  static const MethodChannel _channel = MethodChannel('fr.psalame.car_manager/apps');

  /// La liste / le lancement d'applications n'existe que sur Android.
  static bool get appsSupported => !kIsWeb && Platform.isAndroid;

  static Future<List<InstalledApp>> installedApps() async {
    if (!appsSupported) return [];
    final raw = await _channel.invokeListMethod<Map>('getLaunchableApps') ?? [];
    return raw
        .map((m) => InstalledApp(name: (m['name'] ?? '') as String, package: (m['package'] ?? '') as String))
        .where((a) => a.package.isNotEmpty)
        .toList();
  }

  /// Lance l'application ; false si elle n'est plus installée.
  static Future<bool> launchApp(String package) async {
    if (!appsSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('launchApp', {'package': package}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Ajoute https:// si aucun schéma n'est saisi ; renvoie null si ce n'est pas une adresse web exploitable.
  static Uri? parseWebUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    final withScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(trimmed) ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty || !uri.host.contains('.')) {
      return null;
    }
    return uri;
  }

  static Future<bool> openUrl(String url) async {
    final uri = parseWebUrl(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
