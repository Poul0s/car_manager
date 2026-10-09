
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Clé du ScaffoldMessenger de l'application : permet d'afficher un message depuis n'importe où, y compris
/// pour une erreur survenue loin de tout écran.
final GlobalKey<ScaffoldMessengerState> appMessengerKey = GlobalKey<ScaffoldMessengerState>();

String _lastMessage = '';
DateTime _lastShown = DateTime.fromMillisecondsSinceEpoch(0);

/// Description courte et lisible d'une erreur, pour l'utilisateur.
String describeError(Object error) {
  final text = error.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  return text.length > 220 ? '${text.substring(0, 220)}…' : text;
}

/// Affiche une erreur à l'utilisateur (message avec bouton « Copier »), sans répéter le même message en rafale.
void reportError(Object error, {DateTime? now}) {
  final message = 'Une erreur est survenue : ${describeError(error)}';
  final time = now ?? DateTime.now();
  if (message == _lastMessage && time.difference(_lastShown) < const Duration(seconds: 5)) return;
  _lastMessage = message;
  _lastShown = time;

  appMessengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 12),
      action: SnackBarAction(label: 'Copier', onPressed: () => Clipboard.setData(ClipboardData(text: message))),
    ));
}

/// Fait remonter à l'utilisateur les erreurs qui, jusque-là, restaient silencieuses en version release
/// (opération asynchrone qui échoue dans un bouton, erreur d'affichage...). À appeler une fois au démarrage.
void installErrorReporting() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    reportError(details.exception);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('Erreur non gérée : $error\n$stack');
    reportError(error);
    return true; // gérée : pas de plantage
  };
}
