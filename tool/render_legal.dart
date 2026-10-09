// Génère les pages web des documents juridiques (HTML autonome) à partir des mêmes fichiers Markdown que ceux
// affichés dans l'application, avec les informations de `lib/legal/legal_info.dart`.
//
//   dart run tool/render_legal.dart            -> build/legal_site/*.html
//   dart run tool/render_legal.dart mon_dossier
//
// Les pages obtenues sont à mettre en ligne (le Play Store exige une URL publique pour la politique de confidentialité).
import 'dart:io';

import 'package:car_manager/legal/legal_info.dart';
import 'package:car_manager/legal/legal_markdown.dart';

const _documents = {
  'politique_de_confidentialite': 'Politique de confidentialité',
  'conditions_utilisation': 'Conditions d\'utilisation',
  'mentions_legales': 'Mentions légales',
};

void main(List<String> args) {
  final outDir = Directory(args.isNotEmpty ? args.first : 'build/legal_site')..createSync(recursive: true);

  final missing = LegalInfo.missingFields;
  if (missing.isNotEmpty) {
    stderr.writeln('ATTENTION : informations obligatoires non renseignées dans lib/legal/legal_info.dart :');
    for (final field in missing) {
      stderr.writeln('  - $field');
    }
    stderr.writeln('Les pages générées sont incomplètes : ne les publiez pas avant de les avoir renseignées.\n');
  }

  for (final entry in _documents.entries) {
    final source = File('docs/legal/${entry.key}.md').readAsStringSync();
    final unknown = unknownPlaceholders(source, LegalInfo.placeholders);
    if (unknown.isNotEmpty) {
      stderr.writeln('Erreur : clés inconnues dans ${entry.key}.md : ${unknown.join(', ')}');
      exitCode = 1;
      return;
    }
    final html = legalMarkdownToHtml(fillPlaceholders(source, LegalInfo.placeholders), title: '${entry.value} - ${LegalInfo.appName}');
    File('${outDir.path}/${entry.key}.html').writeAsStringSync(html);
    stdout.writeln('${outDir.path}/${entry.key}.html');
  }

  // page d'accueil minimale (lien vers les trois documents)
  final links = _documents.entries.map((e) => '<li><a href="${e.key}.html">${e.value}</a></li>').join('\n');
  File('${outDir.path}/index.html').writeAsStringSync('''<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${LegalInfo.appName}</title>
<style>body{font-family:system-ui,sans-serif;max-width:40rem;margin:2rem auto;padding:0 1.25rem;line-height:1.7}</style></head>
<body><h1>${LegalInfo.appName}</h1><ul>
$links
</ul></body></html>
''');
}
