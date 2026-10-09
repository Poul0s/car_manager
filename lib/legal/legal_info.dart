/// Informations légales de l'éditeur : une SEULE source pour les mentions légales, la politique de confidentialité et
/// les conditions d'utilisation (affichées dans l'application et exportées en pages web par `tool/render_legal.dart`).
///
/// Les champs vides sont simplement omis des documents. Ceux qui sont obligatoires pour vendre l'application
/// (voir [missingFields]) sont signalés par un bandeau dans l'écran « Informations légales » en version debug.
///
/// Fichier volontairement sans dépendance Flutter : il est aussi utilisé par un script en ligne de commande.
class LegalInfo {
  const LegalInfo._();

  static const String appName = 'Car Manager';

  /// Date de dernière mise à jour des documents juridiques (à changer à chaque modification de leur contenu).
  static const String documentsUpdated = '9 octobre 2026';

  // ─── Éditeur ──────────────────────────────────────────────────
  static const String publisherName = 'Paul Salamé';

  /// Statut de l'éditeur, ex. « Entrepreneur individuel (micro-entrepreneur) ». À RENSEIGNER avant la vente.
  static const String publisherStatus = '';

  /// Adresse postale (une domiciliation est possible). À RENSEIGNER avant la vente.
  static const String publisherAddress = '';

  static const String publisherEmail = 'paul@psalame.fr';

  /// Facultatif.
  static const String publisherPhone = '';

  /// Numéro SIRET de l'activité qui vend l'application. À RENSEIGNER avant la vente.
  static const String siret = '';

  /// Mention de TVA, ex. « TVA non applicable, art. 293 B du CGI » (franchise en base) ou le numéro de TVA intracommunautaire.
  static const String vatNote = '';

  // ─── Médiation de la consommation ─────────────────────────────
  /// Médiateur de la consommation dont relève l'éditeur (adhésion à souscrire). À RENSEIGNER avant la vente.
  static const String mediatorName = '';
  static const String mediatorUrl = '';

  /// Champs obligatoires pour une vente au public (consommateurs) qui n'ont pas encore été renseignés.
  static List<String> get missingFields => [
        if (publisherAddress.isEmpty) 'Adresse de l\'éditeur (publisherAddress)',
        if (publisherStatus.isEmpty) 'Statut de l\'éditeur (publisherStatus)',
        if (siret.isEmpty) 'Numéro SIRET (siret)',
        if (mediatorName.isEmpty || mediatorUrl.isEmpty) 'Médiateur de la consommation (mediatorName, mediatorUrl)',
      ];

  /// Bloc « identité de l'éditeur » en Markdown (champs vides omis).
  static String get publisherBlock => [
        '- **Éditeur** : $publisherName',
        if (publisherStatus.isNotEmpty) '- **Statut** : $publisherStatus',
        if (siret.isNotEmpty) '- **SIRET** : $siret',
        if (publisherAddress.isNotEmpty) '- **Adresse** : $publisherAddress',
        '- **Courriel** : <$publisherEmail>',
        if (publisherPhone.isNotEmpty) '- **Téléphone** : $publisherPhone',
        if (vatNote.isNotEmpty) '- **TVA** : $vatNote',
      ].join('\n');

  /// Section « médiation » en Markdown (titre compris) ; vide tant que le médiateur n'est pas renseigné.
  static String get mediationSection => mediatorName.isEmpty
      ? ''
      : '## Médiation de la consommation\n\n'
          'En cas de litige que nous n\'aurions pas réglé ensemble, vous pouvez recourir gratuitement au médiateur de la '
          'consommation dont relève l\'éditeur : **$mediatorName**${mediatorUrl.isEmpty ? '' : ' ([$mediatorUrl]($mediatorUrl))'}.';

  /// Valeurs substituées aux `{{CLE}}` des documents.
  static Map<String, String> get placeholders => {
        'APP_NAME': appName,
        'UPDATED': documentsUpdated,
        'PUBLISHER_NAME': publisherName,
        'PUBLISHER_EMAIL': publisherEmail,
        'PUBLISHER_BLOCK': publisherBlock,
        'MEDIATION_SECTION': mediationSection,
      };
}
