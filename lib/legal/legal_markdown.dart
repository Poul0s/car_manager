/// Mini-moteur Markdown pour les documents juridiques : titres (#, ##, ###), paragraphes, puces (- ),
/// **gras**, `[liens](url)` et adresses automatiques entre chevrons. Pur Dart : sert à l'affichage dans l'application
/// et à la génération des pages web (`tool/render_legal.dart`).
library;

enum LegalBlockType { h1, h2, h3, paragraph, bullet }

/// Morceau de texte d'un bloc : normal, gras, italique ou lien.
class LegalInline {
  final String text;
  final bool bold;
  final bool italic;
  final String? url;

  const LegalInline(this.text, {this.bold = false, this.italic = false, this.url});

  @override
  bool operator ==(Object other) =>
      other is LegalInline && other.text == text && other.bold == bold && other.italic == italic && other.url == url;

  @override
  int get hashCode => Object.hash(text, bold, italic, url);

  @override
  String toString() => 'LegalInline($text${bold ? ', bold' : ''}${italic ? ', italic' : ''}${url != null ? ', $url' : ''})';
}

class LegalBlock {
  final LegalBlockType type;
  final List<LegalInline> inlines;

  const LegalBlock(this.type, this.inlines);

  String get plainText => inlines.map((i) => i.text).join();
}

final RegExp _placeholder = RegExp(r'\{\{([A-Z_]+)\}\}');

/// Remplace les `{{CLE}}` par leurs valeurs. Une clé inconnue est laissée telle quelle (elle reste visible,
/// et [unknownPlaceholders] permet de la détecter dans les tests).
String fillPlaceholders(String template, Map<String, String> values) =>
    template.replaceAllMapped(_placeholder, (m) => values[m.group(1)] ?? m.group(0)!);

/// Clés `{{CLE}}` utilisées dans [template] mais absentes de [values].
Set<String> unknownPlaceholders(String template, Map<String, String> values) =>
    _placeholder.allMatches(template).map((m) => m.group(1)!).where((key) => !values.containsKey(key)).toSet();

final RegExp _inline = RegExp(r'\*\*(.+?)\*\*|\*([^*\n]+)\*|\[([^\]]+)\]\(([^)\s]+)\)|<((?:https?://[^>\s]+)|(?:[^>\s@]+@[^>\s]+))>');

List<LegalInline> parseInline(String text) {
  final result = <LegalInline>[];
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > last) result.add(LegalInline(text.substring(last, m.start)));
    if (m.group(1) != null) {
      result.add(LegalInline(m.group(1)!, bold: true));
    } else if (m.group(2) != null) {
      result.add(LegalInline(m.group(2)!, italic: true));
    } else if (m.group(3) != null) {
      result.add(LegalInline(m.group(3)!, url: m.group(4)));
    } else {
      final target = m.group(5)!;
      result.add(LegalInline(target, url: target.contains('@') && !target.startsWith('http') ? 'mailto:$target' : target));
    }
    last = m.end;
  }
  if (last < text.length) result.add(LegalInline(text.substring(last)));
  return result;
}

List<LegalBlock> parseLegalMarkdown(String source) {
  final blocks = <LegalBlock>[];
  final paragraph = <String>[];

  void flushParagraph() {
    if (paragraph.isNotEmpty) {
      blocks.add(LegalBlock(LegalBlockType.paragraph, parseInline(paragraph.join(' '))));
      paragraph.clear();
    }
  }

  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      flushParagraph();
    } else if (line.startsWith('### ')) {
      flushParagraph();
      blocks.add(LegalBlock(LegalBlockType.h3, parseInline(line.substring(4))));
    } else if (line.startsWith('## ')) {
      flushParagraph();
      blocks.add(LegalBlock(LegalBlockType.h2, parseInline(line.substring(3))));
    } else if (line.startsWith('# ')) {
      flushParagraph();
      blocks.add(LegalBlock(LegalBlockType.h1, parseInline(line.substring(2))));
    } else if (line.startsWith('- ')) {
      flushParagraph();
      blocks.add(LegalBlock(LegalBlockType.bullet, parseInline(line.substring(2))));
    } else {
      paragraph.add(line.trim());
    }
  }
  flushParagraph();
  return blocks;
}

String _escapeHtml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _inlineHtml(List<LegalInline> inlines) => inlines.map((i) {
      final text = _escapeHtml(i.text);
      if (i.url != null) return '<a href="${_escapeHtml(i.url!)}">$text</a>';
      if (i.bold) return '<strong>$text</strong>';
      return i.italic ? '<em>$text</em>' : text;
    }).join();

/// Page web autonome (HTML + CSS intégré, adaptée au mobile) à partir d'un document Markdown déjà rempli.
String legalMarkdownToHtml(String source, {required String title}) {
  final body = StringBuffer();
  var inList = false;
  for (final block in parseLegalMarkdown(source)) {
    if (block.type != LegalBlockType.bullet && inList) {
      body.writeln('</ul>');
      inList = false;
    }
    switch (block.type) {
      case LegalBlockType.h1:
        body.writeln('<h1>${_inlineHtml(block.inlines)}</h1>');
      case LegalBlockType.h2:
        body.writeln('<h2>${_inlineHtml(block.inlines)}</h2>');
      case LegalBlockType.h3:
        body.writeln('<h3>${_inlineHtml(block.inlines)}</h3>');
      case LegalBlockType.paragraph:
        body.writeln('<p>${_inlineHtml(block.inlines)}</p>');
      case LegalBlockType.bullet:
        if (!inList) {
          body.writeln('<ul>');
          inList = true;
        }
        body.writeln('<li>${_inlineHtml(block.inlines)}</li>');
    }
  }
  if (inList) body.writeln('</ul>');

  return '''<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_escapeHtml(title)}</title>
<style>
body{font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;line-height:1.6;max-width:46rem;margin:0 auto;padding:1rem 1.25rem 3rem;color:#1d1d1f;background:#fff}
h1{font-size:1.6rem;margin-top:1.5rem}h2{font-size:1.2rem;margin-top:2rem;border-bottom:1px solid #ddd;padding-bottom:.25rem}h3{font-size:1.05rem}
a{color:#4a3fb0}li{margin:.25rem 0}
@media (prefers-color-scheme:dark){body{background:#16151b;color:#e6e6ea}h2{border-color:#444}a{color:#a99cff}}
</style>
</head>
<body>
$body</body>
</html>
''';
}
