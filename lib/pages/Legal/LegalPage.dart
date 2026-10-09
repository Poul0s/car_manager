import 'package:car_manager/legal/legal_info.dart';
import 'package:car_manager/legal/legal_markdown.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Documents juridiques affichés dans l'application (fichiers Markdown de `docs/legal/`).
enum LegalDocument {
  privacy('Politique de confidentialité', 'docs/legal/politique_de_confidentialite.md', Icons.privacy_tip_outlined),
  terms('Conditions d\'utilisation', 'docs/legal/conditions_utilisation.md', Icons.gavel_outlined),
  notice('Mentions légales', 'docs/legal/mentions_legales.md', Icons.business_outlined);

  const LegalDocument(this.title, this.assetPath, this.icon);

  final String title;
  final String assetPath;
  final IconData icon;
}

/// Ouvre un document juridique par-dessus tout (y compris depuis une boîte de dialogue), avec le thème sombre de l'application.
Future<void> openLegalDocument(BuildContext context, LegalDocument document, {AssetBundle? bundle}) {
  return Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
    builder: (_) => Theme(data: ThemeData.dark(), child: LegalDocumentPage(document: document, bundle: bundle)),
  ));
}

/// Écran « Informations légales » : documents, licences des composants, contact.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, this.bundle});

  /// Remplaçable dans les tests.
  final AssetBundle? bundle;

  @override
  Widget build(BuildContext context) {
    final missing = LegalInfo.missingFields;

    return Scaffold(
      appBar: AppBar(title: const Text('Informations légales')),
      body: ListView(
        children: [
          // Bandeau réservé au développeur : les champs obligatoires pour vendre l'application ne sont pas tous renseignés
          if (kDebugMode && missing.isNotEmpty)
            Container(
              key: const ValueKey('legal_missing_banner'),
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.orange.shade900, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Développeur : informations à renseigner avant la mise en vente', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  for (final field in missing) Text('• $field'),
                  const SizedBox(height: 4),
                  const Text('Fichier : lib/legal/legal_info.dart (bandeau visible en version debug uniquement).', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          for (final document in LegalDocument.values)
            ListTile(
              leading: Icon(document.icon),
              title: Text(document.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openLegalDocument(context, document, bundle: bundle),
            ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Licences des composants'),
            subtitle: const Text('Logiciels libres utilisés par l\'application'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: LegalInfo.appName,
              applicationLegalese: '© 2026 ${LegalInfo.publisherName}',
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Contact'),
            subtitle: Text(LegalInfo.publisherEmail),
            onTap: () => launchUrl(Uri(scheme: 'mailto', path: LegalInfo.publisherEmail)),
          ),
        ],
      ),
    );
  }
}

/// Affichage d'un document Markdown de `docs/legal/`, avec les informations de l'éditeur ([LegalInfo]) insérées.
class LegalDocumentPage extends StatefulWidget {
  const LegalDocumentPage({super.key, required this.document, this.bundle});

  final LegalDocument document;
  final AssetBundle? bundle;

  @override
  State<LegalDocumentPage> createState() => _LegalDocumentPageState();
}

class _LegalDocumentPageState extends State<LegalDocumentPage> {
  late final Future<List<LegalBlock>> _blocks = _load();
  final List<TapGestureRecognizer> _recognizers = [];

  Future<List<LegalBlock>> _load() async {
    final source = await (widget.bundle ?? rootBundle).loadString(widget.document.assetPath);
    return parseLegalMarkdown(fillPlaceholders(source, LegalInfo.placeholders));
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(url);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
    if (!opened) messenger.showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir ce lien')));
  }

  TextSpan _span(List<LegalInline> inlines, TextStyle base) {
    return TextSpan(
      style: base,
      children: [
        for (final inline in inlines)
          if (inline.url != null)
            TextSpan(
              text: inline.text,
              style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline, fontWeight: inline.bold ? FontWeight.bold : null),
              recognizer: (TapGestureRecognizer()..onTap = () => _openLink(inline.url!)).also(_recognizers.add),
            )
          else
            TextSpan(
              text: inline.text,
              style: inline.bold || inline.italic
                  ? TextStyle(fontWeight: inline.bold ? FontWeight.bold : null, fontStyle: inline.italic ? FontStyle.italic : null)
                  : null,
            ),
      ],
    );
  }

  Widget _block(LegalBlock block) {
    final theme = Theme.of(context).textTheme;
    switch (block.type) {
      case LegalBlockType.h1:
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: Text.rich(_span(block.inlines, theme.headlineSmall!)));
      case LegalBlockType.h2:
        return Padding(padding: const EdgeInsets.only(top: 20, bottom: 6), child: Text.rich(_span(block.inlines, theme.titleMedium!.copyWith(fontWeight: FontWeight.bold))));
      case LegalBlockType.h3:
        return Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text.rich(_span(block.inlines, theme.titleSmall!.copyWith(fontWeight: FontWeight.bold))));
      case LegalBlockType.paragraph:
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: Text.rich(_span(block.inlines, theme.bodyMedium!)));
      case LegalBlockType.bullet:
        return Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  '),
              Expanded(child: Text.rich(_span(block.inlines, theme.bodyMedium!))),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.document.title)),
      body: FutureBuilder<List<LegalBlock>>(
        future: _blocks,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Document indisponible : ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          _recognizers
            ..forEach((r) => r.dispose())
            ..clear();
          return SelectionArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final block in snapshot.data!) _block(block)],
            ),
          );
        },
      ),
    );
  }
}

extension<T> on T {
  T also(void Function(T) action) {
    action(this);
    return this;
  }
}
