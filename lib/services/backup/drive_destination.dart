import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

/// Fournit un jeton d'accès Drive. [interactive] autorise l'affichage d'écrans Google (connexion, consentement) ;
/// sinon il ne doit réussir que si l'utilisateur est déjà connecté. Renvoie null si impossible sans interaction.
typedef DriveTokenProvider = Future<String?> Function({required bool interactive});

/// Connexion Google pour Drive, limitée au dossier privé de l'application (scope drive.appdata) :
/// l'app ne peut ni voir ni modifier les autres fichiers du Drive de l'utilisateur.
class DriveAuth {
  static const List<String> scopes = ['https://www.googleapis.com/auth/drive.appdata'];

  /// ID d'un client OAuth « Application Web » (facultatif) : inutile pour la sauvegarde Drive, qui n'utilise que
  /// l'autorisation Android (nom de package + SHA-1). Peut être fourni à la compilation si un jour nécessaire :
  /// --dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com
  static const String serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// ID d'un client OAuth « iOS » (nom de domaine inversé = schéma d'URL de l'Info.plist) : obligatoire sur iOS, où
  /// Google n'identifie pas l'application par son nom de package + SHA-1. À fournir à la compilation :
  /// --dart-define=GOOGLE_IOS_CLIENT_ID=xxx.apps.googleusercontent.com (voir docs/ios.md)
  static const String iosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// Faux sur un iOS compilé sans client OAuth iOS : la connexion Google ne pourrait pas aboutir.
  static bool get isAvailable => !Platform.isIOS || iosClientId.isNotEmpty;

  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS && iosClientId.isNotEmpty ? iosClientId : null,
      serverClientId: serverClientId.isEmpty ? null : serverClientId,
    );
    _initialized = true;
  }

  static Future<String?> accessToken({required bool interactive}) async {
    try {
      await _ensureInitialized();
      final client = GoogleSignIn.instance.authorizationClient;
      final silent = await client.authorizationForScopes(scopes);
      if (silent != null) return silent.accessToken;
      if (!interactive) return null;
      return (await client.authorizeScopes(scopes)).accessToken;
    } on GoogleSignInException catch (e) {
      if (!interactive && e.code != GoogleSignInExceptionCode.clientConfigurationError) return null;
      throw BackupException(_describe(e));
    }
  }

  /// Jeton refusé par Google (révoqué, expiré) : on l'oublie pour en obtenir un neuf.
  static Future<void> invalidate(String token) async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(accessToken: token);
    } catch (_) {}
  }

  static Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  static String _describe(GoogleSignInException e) {
    // Google refuse une application dont le nom de package / SHA-1 ne correspond à aucun client OAuth du projet Cloud
    final detail = e.description ?? '';
    // fermeture de l'écran de consentement : le SDK Google la signale par une erreur « 16 : Cancelled by user »
    if (detail.contains('Cancelled by user') || detail.contains('16:')) return 'Connexion Google annulée';
    if (detail.contains('UNREGISTERED_ON_API_CONSOLE') || detail.contains('DEVELOPER_ERROR')) {
      return 'Application non enregistrée auprès de Google (client OAuth, nom de package ou empreinte SHA-1) : voir docs/sauvegarde_google_drive.md';
    }
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Connexion Google annulée';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Configuration Google incorrecte (client OAuth, nom de package ou empreinte SHA-1) : voir docs/sauvegarde_google_drive.md';
      case GoogleSignInExceptionCode.interrupted:
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Connexion Google impossible pour le moment, réessayez';
      default:
        return 'Connexion Google impossible : ${e.description ?? e.code.name}';
    }
  }
}

/// Sauvegardes dans le dossier privé de l'application sur Google Drive (API REST, sans client Google lourd).
class DriveBackupDestination implements BackupDestination {
  DriveBackupDestination(this._tokenProvider, {http.Client? client}) : _client = client ?? http.Client();

  final DriveTokenProvider _tokenProvider;
  final http.Client _client;

  /// Premier jeton demandé sans interaction (tâche de fond, sauvegarde automatique) : s'il manque,
  /// l'utilisateur doit se reconnecter depuis l'écran de sauvegarde.
  Future<String> _token({bool interactive = false}) async {
    final token = await _tokenProvider(interactive: interactive);
    if (token == null) {
      throw const BackupAuthRequired('Reconnexion à Google nécessaire : ouvrez l\'écran Sauvegarde');
    }
    return token;
  }

  /// Envoie la requête avec un jeton ; si Google répond 401, renouvelle le jeton une fois et réessaie.
  Future<http.Response> _send(Future<http.Response> Function(Map<String, String> headers) request) async {
    var token = await _token();
    var response = await request({'Authorization': 'Bearer $token'});
    if (response.statusCode == 401) {
      await DriveAuth.invalidate(token);
      token = await _token();
      response = await request({'Authorization': 'Bearer $token'});
    }
    _check(response);
    return response;
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401) throw const BackupAuthRequired('Accès à Google Drive refusé : reconnectez-vous depuis l\'écran Sauvegarde');
    String reason = '';
    try {
      final error = (jsonDecode(response.body) as Map)['error'];
      if (error is Map) {
        reason = (error['message'] ?? '').toString();
        final errors = error['errors'];
        if (errors is List && errors.isNotEmpty && (errors.first as Map)['reason'] == 'storageQuotaExceeded') {
          throw const BackupException('Espace Google Drive insuffisant');
        }
      }
    } on BackupException {
      rethrow;
    } catch (_) {}
    if (code == 403) throw BackupAuthRequired('Accès à Google Drive non autorisé${reason.isEmpty ? '' : ' ($reason)'}');
    throw BackupException('Erreur Google Drive ($code)${reason.isEmpty ? '' : ' : $reason'}');
  }

  @override
  Future<void> upload(String name, Uint8List bytes) async {
    // envoi « resumable » : d'abord la description du fichier, puis le contenu à l'adresse renvoyée
    final start = await _send((headers) => _client.post(
          Uri.parse('https://www.googleapis.com/upload/drive/v3/files?uploadType=resumable'),
          headers: {
            ...headers,
            'Content-Type': 'application/json; charset=UTF-8',
            'X-Upload-Content-Type': 'application/zip',
            'X-Upload-Content-Length': '${bytes.length}',
          },
          body: jsonEncode({'name': name, 'parents': ['appDataFolder'], 'mimeType': 'application/zip'}),
        ));
    final location = start.headers['location'];
    if (location == null) throw const BackupException('Réponse inattendue de Google Drive');

    await _send((headers) => _client.put(
          Uri.parse(location),
          headers: {...headers, 'Content-Type': 'application/zip'},
          body: bytes,
        ));
  }

  @override
  Future<List<BackupEntry>> list() async {
    final entries = <BackupEntry>[];
    String? pageToken;
    do {
      final uri = Uri.https('www.googleapis.com', '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name contains '${BackupDestination.filePrefix}' and trashed = false",
        'orderBy': 'createdTime desc',
        'pageSize': '100',
        'fields': 'nextPageToken,files(id,name,size,createdTime)',
        'pageToken': ?pageToken,
      });
      final response = await _send((headers) => _client.get(uri, headers: headers));
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      for (final file in (json['files'] as List? ?? const [])) {
        final name = (file['name'] ?? '') as String;
        if (!BackupDestination.isBackupFile(name)) continue;
        entries.add(BackupEntry(
          id: file['id'] as String,
          name: name,
          size: int.tryParse('${file['size'] ?? 0}') ?? 0,
          createdAt: DateTime.tryParse('${file['createdTime']}')?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0),
        ));
      }
      pageToken = json['nextPageToken'] as String?;
    } while (pageToken != null);

    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<Uint8List> download(BackupEntry entry) async {
    final response = await _send((headers) => _client.get(
          Uri.https('www.googleapis.com', '/drive/v3/files/${entry.id}', {'alt': 'media'}),
          headers: headers,
        ));
    return response.bodyBytes;
  }

  @override
  Future<void> delete(BackupEntry entry) async {
    await _send((headers) => _client.delete(Uri.https('www.googleapis.com', '/drive/v3/files/${entry.id}'), headers: headers));
  }

  /// Adresse du compte connecté (affichage). null si indisponible.
  Future<String?> accountEmail() async {
    try {
      final response = await _send((headers) => _client.get(
            Uri.https('www.googleapis.com', '/drive/v3/about', {'fields': 'user(emailAddress)'}),
            headers: headers,
          ));
      return ((jsonDecode(response.body) as Map)['user'] as Map?)?['emailAddress'] as String?;
    } catch (_) {
      return null;
    }
  }
}
