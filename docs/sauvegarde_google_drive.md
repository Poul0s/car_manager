# Sauvegarde sur Google Drive : configuration

La sauvegarde dans **un dossier de votre choix** ne demande aucune configuration.
La sauvegarde sur **Google Drive** demande de déclarer l'application auprès de Google (une seule fois).

L'application n'utilise que le droit `drive.appdata` : elle écrit dans un dossier **caché et privé** de votre Drive
et ne peut ni voir ni modifier vos autres fichiers. Ce droit est « non sensible » : Google n'exige pas de validation de l'application.

## 1. Projet Google Cloud

1. Ouvrir <https://console.cloud.google.com/> et créer un projet (ex. « Car Manager »).
2. **API et services → Bibliothèque** : activer **Google Drive API**.
3. **API et services → Écran de consentement OAuth** :
   - type d'utilisateur **Externe**, nom de l'application, votre adresse e-mail ;
   - **Champs d'application** : ajouter `https://www.googleapis.com/auth/drive.appdata` ;
   - tant que l'application est en mode « Test », ajouter votre compte (et le compte de test) dans **Utilisateurs test**.
   - Pour un usage durable : **Publier l'application** (statut « En production »). En mode « Test », Google fait expirer l'autorisation au bout de 7 jours.

## 2. Identifiants OAuth (API et services → Identifiants → Créer des identifiants → ID client OAuth)

Créer **deux** identifiants de type **Android** :

| Version | Nom de package | Empreinte SHA-1 |
|---|---|---|
| release | `fr.psalame.car_manager` | `FB:EC:3C:EA:E3:B2:62:DB:5B:47:A4:0A:31:F2:7C:FE:1E:DD:C8:A7` |
| debug   | `fr.psalame.car_manager.debug` | `51:EF:66:21:30:D5:DD:BD:D9:B1:85:CA:53:CA:A0:00:0D:75:80:A8` |

Aucun identifiant « Application Web » n'est nécessaire.

Ces empreintes sont celles de `android/key.properties` (release) et de `~/.android/debug.keystore` (debug) sur la machine
qui a servi à les générer. Pour les revoir :
`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`.
Si vous changez de clé de signature (ou publiez sur le Play Store avec la signature Google Play), ajoutez son SHA-1.

## 3. Compiler

Rien de particulier : `flutter run` / `flutter build apk --release` suffisent, il n'y a aucun identifiant à passer à la compilation.
(Les fichiers téléchargés depuis la console peuvent être rangés dans un dossier `google_secrets/`, ignoré par git : l'application n'en lit aucun.)

## Dépannage

- **« Application non enregistrée auprès de Google »** : nom de package ou SHA-1 manquant/faux dans l'identifiant Android
  (la prise en compte d'un nouvel identifiant peut prendre quelques minutes).
- **« Accès bloqué : l'application n'a pas terminé la procédure de validation » (erreur 403 access_denied)** : l'application est en mode « Test »
  et le compte utilisé n'est pas dans la liste des **Utilisateurs test** (écran de consentement OAuth). Ajoutez-le, ou publiez l'application.
- **« Reconnexion à Google nécessaire »** : l'autorisation a expiré ou été révoquée (mode Test : 7 jours). Ouvrir *Sauvegarde et restauration* et
  choisir à nouveau Google Drive.
- La sauvegarde automatique tourne en tâche de fond environ à la fréquence choisie (Android peut la décaler pour économiser la batterie) ;
  l'application rattrape aussi une sauvegarde en retard à chaque ouverture.
