# Mise en vente : obligations et liste de contrôle (France / Union européenne)

> Ce document est une aide-mémoire, **pas un conseil juridique**. Les textes évoluent et dépendent de votre situation : faites relire
> l'essentiel (statut, CGU, mentions légales) par un juriste ou votre chambre de commerce / expert-comptable avant de publier.

## 0. Ce qui est déjà fait dans le dépôt

- Application entièrement en français, y compris les composants système (sélecteur de date, boutons) — loi Toubon.
- Écran **Informations légales** (menu du profil) : politique de confidentialité, conditions d'utilisation, mentions légales, licences des composants, contact.
- Licence des composants open source + licence du code + avertissement sur l'icône dans la page « Licences » (BSD / MIT / Apache exigent de reproduire leurs mentions).
- Information et confirmation avant la première connexion à Google Drive (ce qui part, où, comment arrêter).
- Permissions réduites au nécessaire (les accès à la photothèque / au stockage ajoutés par un plugin ont été retirés).
- Documents rédigés dans `docs/legal/*.md` (une seule source pour l'app et pour les pages web) ; informations de l'éditeur dans `lib/legal/legal_info.dart`.

## 1. À FAIRE AVANT DE VENDRE (je ne peux pas le faire à votre place)

1. **Renseigner `lib/legal/legal_info.dart`** : adresse, statut, SIRET, mention de TVA, médiateur (le bandeau orange de l'écran « Informations légales » en version debug liste ce qui manque).
2. **Statut professionnel.** Vendre une application, même à bas prix, est une activité commerciale dès qu'elle est habituelle : déclarez-vous (micro-entreprise / entreprise individuelle, guichet unique des formalités d'entreprises : <https://formalites.entreprises.gouv.fr>), obtenez un SIRET, et voyez les obligations fiscales et sociales (impôt, cotisations, franchise en base de TVA ou TVA). Les revenus des ventes sont à déclarer.
3. **Médiateur de la consommation.** Un professionnel qui vend à des consommateurs doit leur permettre de recourir gratuitement à un médiateur de la consommation et leur communiquer ses coordonnées (code de la consommation, art. L.611-1 et suivants, L.616-1). Choisissez-en un dans la liste officielle (<https://www.economie.gouv.fr/mediation-conso>), souscrivez, puis renseignez `mediatorName` et `mediatorUrl`. Vérifiez si votre situation vous dispense de l'adhésion.
4. **Publier les pages web des documents.** Le Play Store exige l'URL **publique** d'une politique de confidentialité :
   ```bash
   dart run tool/render_legal.dart      # génère build/legal_site/*.html (avertit si des champs manquent)
   ```
   Mettez ce dossier en ligne (n'importe quel hébergement statique, GitHub Pages…). Si vous publiez sur un site, ses mentions légales doivent indiquer l'hébergeur (loi LCEN du 21 juin 2004, art. 6-III).
5. **L'icône générée par IA.** Vérifiez que les conditions de l'outil utilisé autorisent l'usage commercial, et qu'elle ne ressemble pas à une marque existante. Une image entièrement générée par IA n'est en général pas protégée par le droit d'auteur : vous ne pouvez pas empêcher sa copie. Si l'icône compte pour votre image de marque, envisagez de la faire redessiner.
6. **Relire les trois documents** (`docs/legal/`) : ils décrivent le fonctionnement actuel de l'application. **Toute nouvelle fonctionnalité qui touche aux données** (compte, serveur, statistiques d'usage, publicité, nouvelle permission…) impose de les mettre à jour — et de changer `documentsUpdated` dans `legal_info.dart`.

## 2. Google Play Console

### Fiche et déclarations
- **Statut de professionnel (« trader », règlement européen sur les services numériques)** : à déclarer dans la console ; vos nom, adresse, téléphone et courriel sont alors affichés aux acheteurs de l'UE. Prévoyez des coordonnées que vous acceptez de rendre publiques (une domiciliation est possible pour l'adresse).
- **Politique de confidentialité** : URL des pages générées à l'étape 1.4.
- **Public cible** : pas destinée aux enfants. **Publicités** : aucune. **Accès à l'application** : aucun compte nécessaire.
- **Pays de distribution** : les documents sont en français. Pour vendre dans d'autres pays de l'UE, l'information du consommateur doit y être comprise : limitez-vous à la France et aux pays francophones, ou faites traduire les documents et la fiche.
- **Fiche du store** : indiquez clairement le prix TTC, les fonctions principales et les limites (pas de compte, pas de synchronisation entre appareils sauf sauvegarde manuelle).
- **Rapport de pré-lancement** : vérifiez les alertes éventuelles sur les services au premier plan (le plugin de tâches en arrière-plan en déclare un) et sur les permissions.

### Formulaire « Sécurité des données » — réponses suggérées (à confirmer d'après les questions exactes de la console)
- *Collectez-vous ou partagez-vous des données utilisateur ?* **L'éditeur ne collecte aucune donnée** : tout reste sur l'appareil. Aucun SDK d'analyse, de publicité ni de rapport d'erreurs n'est intégré.
- Les sauvegardes facultatives envoyées par l'utilisateur dans son propre Google Drive peuvent devoir être déclarées comme un transfert initié par l'utilisateur ; lisez attentivement les définitions de la console et, dans le doute, déclarez-le (les données concernées : informations financières saisies par l'utilisateur, photos et fichiers).
- *Les données sont-elles chiffrées en transit ?* Oui (HTTPS pour Google Drive). *Pouvez-vous demander la suppression ?* Oui, directement dans l'application (aucun compte).

### Écran de consentement OAuth (Google Cloud)
- Renseignez : nom de l'application, adresse d'assistance, **URL de la politique de confidentialité**, domaine autorisé correspondant, courriel du développeur.
- **Publiez l'application** (« En production ») : en mode « Test », l'autorisation expire au bout de 7 jours. L'autorisation demandée (`drive.appdata`) est « non sensible » : aucune validation par Google n'est requise.
- Le texte « utilisation limitée » exigé par la politique des API Google figure déjà dans la politique de confidentialité.

## 3. Rappel des règles qui s'appliquent à la vente

| Sujet | Règle (France / UE) | Où c'est traité |
|---|---|---|
| Identification du vendeur | Loi LCEN art. 6-III ; code de la consommation art. L.111-1 | Mentions légales, fiche du store |
| Droit de rétractation | 14 jours ; exception pour le contenu numérique dont l'exécution a commencé avec l'accord du consommateur (art. L.221-28) | Conditions d'utilisation art. 4, règles de la boutique |
| Garanties légales | Conformité des contenus numériques (art. L.224-25-1 et s.) et vices cachés (code civil art. 1641 et s.) : **non excluables** | Conditions d'utilisation art. 5 |
| Clauses de limitation de responsabilité | Inopposables au consommateur pour ce que la loi interdit de limiter | Conditions d'utilisation art. 9 |
| Données personnelles | RGPD et loi Informatique et Libertés ; information claire ; droits de la personne | Politique de confidentialité, consentement Google Drive |
| Langue | Loi Toubon : information du consommateur en français | Application et documents en français |
| Médiation | Code de la consommation art. L.611-1 et s., L.616-1 | `legal_info.dart` (à renseigner) |
| Licences open source | BSD / MIT / Apache : reproduire les mentions de copyright dans les distributions | Page « Licences » de l'application |
| Licence du code source | PolyForm Noncommercial : tout usage commercial par un tiers requiert votre accord | `LICENSE`, `README.md` |
