# Application iOS (iPhone / iPad)

L'application est la même qu'Android (Flutter). La configuration iOS est dans `ios/`. **iOS ne se compile que sur un Mac avec Xcode** :
rien de ce qui suit ne peut être construit depuis Linux ou Windows.

## Compiler

Prérequis : macOS, Xcode (dernière version stable), [CocoaPods](https://cocoapods.org) (`brew install cocoapods`).

```bash
flutter pub get
open ios/Runner.xcworkspace          # Runner > Signing & Capabilities : choisir votre Team (compte Apple Developer)
flutter run -d <iphone>              # ou : flutter build ipa
```

- **Identifiant de l'app (Bundle ID)** : `fr.psalame.carManager` (les tirets bas sont interdits dans un identifiant iOS, d'où la différence avec
  l'`applicationId` Android `fr.psalame.car_manager`). À modifier dans Xcode (Runner > General) si besoin.
- Version : `version:` de `pubspec.yaml` (nom de version + numéro de build), comme pour Android.
- Les tâches de fond et les notifications ne se testent que sur un **vrai appareil** (pas dans le simulateur).

## Ce qui fonctionne différemment d'Android

| Fonction | Android | iOS |
|---|---|---|
| Rappels d'entretien | tâche quotidienne fiable | tâche de fond **facultative** (iOS décide si et quand elle tourne) + vérification **à l'ouverture de l'app, une fois par jour** |
| Rappel d'échéance d'assurance (9 h) | tâche différée | notification **programmée auprès du système** (heure exacte, même app fermée) |
| Sauvegarde automatique | périodique, à la fréquence choisie | iOS choisit le moment ; une sauvegarde en retard est rattrapée à l'ouverture de l'app |
| Sauvegarde dans un dossier | oui (Storage Access Framework) | **non proposé** (n'existe pas sous iOS) ; Google Drive ou export manuel |
| Lancer l'app de déclaration de sinistre | liste des apps installées | non disponible : le lien web fonctionne |
| Permission de notifications | demandée au premier lancement | idem |

L'utilisateur doit laisser « Actualisation en arrière-plan » activée (Réglages > Général) pour que les tâches de fond aient une chance de tourner.

## Sauvegarde Google Drive sur iOS (à configurer une fois)

Sans cette configuration, l'option Google Drive est grisée sur iOS (« Indisponible dans cette version »).

1. Console Google Cloud (le même projet qu'Android, voir `sauvegarde_google_drive.md`) > Identifiants > Créer un ID client OAuth > type **iOS**,
   avec l'identifiant de bundle `fr.psalame.carManager`.
2. Dans `ios/Flutter/Google.xcconfig`, renseigner `GOOGLE_IOS_REVERSED_CLIENT_ID` : l'ID client **écrit à l'envers**
   (`123-abc.apps.googleusercontent.com` devient `com.googleusercontent.apps.123-abc`).
3. Compiler avec l'ID client normal :
   ```bash
   flutter run --dart-define=GOOGLE_IOS_CLIENT_ID=123-abc.apps.googleusercontent.com
   flutter build ipa --dart-define=GOOGLE_IOS_CLIENT_ID=123-abc.apps.googleusercontent.com
   ```

## Mise en vente sur l'App Store (à faire)

- **Documents juridiques** (`docs/legal/`) : ils parlent aujourd'hui d'Android et de Google Play uniquement (sauvegarde automatique d'Android, « distribuée par Google Play »,
  « protégé par Android »). Adapter pour mentionner l'App Store et la sauvegarde iCloud d'iOS (les données de l'app, stockées dans le dossier Documents, sont incluses
  dans les sauvegardes iCloud / ordinateur de l'iPhone), puis changer `documentsUpdated` dans `lib/legal/legal_info.dart`.
- **Fiche App Store Connect** : URL de la politique de confidentialité (voir `publication_store.md`), « étiquettes de confidentialité » : aucune donnée collectée par l'éditeur
  (même réponse que pour Google Play), et le statut de professionnel (trader, règlement européen sur les services numériques).
- **Chiffrement** : `ITSAppUsesNonExemptEncryption = false` est déjà dans l'Info.plist (l'app n'utilise que le HTTPS standard).
- **Manifeste de confidentialité Apple** : `ios/Runner/PrivacyInfo.xcprivacy` (aucun suivi). Les plugins fournissent le leur ; si Xcode signale
  une API « raison requise » utilisée par l'app elle-même, ajoutez-la à ce fichier.
- Captures d'écran obligatoires pour iPhone (et iPad, l'app étant compatible iPad).
- Le compte Apple Developer est payant (99 $ / an).
