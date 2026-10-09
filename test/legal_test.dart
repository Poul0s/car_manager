import 'dart:io';
import 'dart:typed_data';

import 'package:car_manager/legal/app_licenses.dart';
import 'package:car_manager/legal/legal_info.dart';
import 'package:car_manager/legal/legal_markdown.dart';
import 'package:car_manager/pages/Backup/DriveConsentDialog.dart';
import 'package:car_manager/pages/Legal/LegalPage.dart';
import 'package:car_manager/services/backup/backup_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

String read(String path) => File(path).readAsStringSync();

/// Lit les documents directement sur le disque, avec un cache neuf à chaque test (le cache des assets de Flutter
/// survit d'un test à l'autre et perturbe le chargement asynchrone du test suivant).
class FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(await File(key).readAsBytes()));
}

const documents = ['politique_de_confidentialite', 'conditions_utilisation', 'mentions_legales'];

void main() {
  group('moteur Markdown', () {
    test('titres, paragraphes sur plusieurs lignes, puces', () {
      final blocks = parseLegalMarkdown('# Titre\n\nPremière ligne\nsuite du paragraphe\n\n## Sous-titre\n- un\n- deux\n\n### Petit');
      expect(blocks.map((b) => b.type), [LegalBlockType.h1, LegalBlockType.paragraph, LegalBlockType.h2, LegalBlockType.bullet, LegalBlockType.bullet, LegalBlockType.h3]);
      expect(blocks[1].plainText, 'Première ligne suite du paragraphe');
      expect(blocks[3].plainText, 'un');
    });

    test('gras, italique, liens et adresses automatiques', () {
      expect(parseInline('a **b** c *d* [e](https://x.fr/y) <https://z.fr> <moi@x.fr>'), [
        const LegalInline('a '),
        const LegalInline('b', bold: true),
        const LegalInline(' c '),
        const LegalInline('d', italic: true),
        const LegalInline(' '),
        const LegalInline('e', url: 'https://x.fr/y'),
        const LegalInline(' '),
        const LegalInline('https://z.fr', url: 'https://z.fr'),
        const LegalInline(' '),
        const LegalInline('moi@x.fr', url: 'mailto:moi@x.fr'),
      ]);
    });

    test('substitution des clés : connues remplacées, inconnues laissées et détectées', () {
      const template = 'Bonjour {{NOM}}, {{INCONNUE}} et {{NOM}}';
      expect(fillPlaceholders(template, {'NOM': 'Paul'}), 'Bonjour Paul, {{INCONNUE}} et Paul');
      expect(unknownPlaceholders(template, {'NOM': 'Paul'}), {'INCONNUE'});
    });

    test('HTML : structure, échappement, liens', () {
      final html = legalMarkdownToHtml('# A & B\n\n- <x@y.fr> et **gras**\n\nTexte <script>', title: 'T <1>');
      expect(html, contains('<html lang="fr">'));
      expect(html, contains('<title>T &lt;1&gt;</title>'));
      expect(html, contains('<h1>A &amp; B</h1>'));
      expect(html, contains('<ul>\n<li><a href="mailto:x@y.fr">x@y.fr</a> et <strong>gras</strong></li>\n</ul>'));
      expect(html, contains('<p>Texte &lt;script&gt;</p>')); // jamais de HTML brut venant du texte
    });
  });

  group('documents juridiques', () {
    test('aucune clé {{...}} inconnue, aucune clé résiduelle après substitution', () {
      for (final name in documents) {
        final source = read('docs/legal/$name.md');
        expect(unknownPlaceholders(source, LegalInfo.placeholders), isEmpty, reason: name);
        expect(fillPlaceholders(source, LegalInfo.placeholders), isNot(contains('{{')), reason: name);
        expect(source, contains('Dernière mise à jour'), reason: name);
      }
    });

    test('la politique de confidentialité contient ses mentions obligatoires', () {
      final policy = fillPlaceholders(read('docs/legal/politique_de_confidentialite.md'), LegalInfo.placeholders);
      for (final needle in [
        'RGPD', 'CNIL', 'droit', 'portabilité', 'Google Drive', 'drive.appdata',
        'https://myaccount.google.com/permissions', 'Limited Use', 'chiffrés', LegalInfo.publisherEmail, LegalInfo.publisherName,
        'ni traceur', 'ni statistiques d\'usage',
      ]) {
        expect(policy, contains(needle), reason: needle);
      }
    });

    test('les conditions d\'utilisation réservent les droits impératifs du consommateur', () {
      final terms = fillPlaceholders(read('docs/legal/conditions_utilisation.md'), LegalInfo.placeholders);
      for (final needle in ['garantie légale de conformité', 'L.224-25-1', 'vices cachés', 'rétractation', 'L.221-28', 'faute lourde', 'dommage corporel', 'droit français', 'à titre privé comme professionnel']) {
        expect(terms, contains(needle), reason: needle);
      }
    });

    test('mentions légales : licences, IA, marques ; plus de référence à la plateforme européenne de règlement des litiges (fermée en 2025)', () {
      final notice = fillPlaceholders(read('docs/legal/mentions_legales.md'), LegalInfo.placeholders);
      for (final needle in ['PolyForm Noncommercial', 'intelligence artificielle', 'marques de Google', LegalInfo.publisherName, 'Directeur de la publication']) {
        expect(notice, contains(needle), reason: needle);
      }
      for (final name in documents) {
        expect(read('docs/legal/$name.md').toLowerCase(), isNot(contains('règlement en ligne des litiges')), reason: name);
      }
    });

    test('cohérence avec l\'application : les chiffres et affirmations de la politique sont ceux du code', () {
      final policy = read('docs/legal/politique_de_confidentialite.md');
      expect(policy, contains('Les ${BackupService.keepCount} plus récentes sont conservées'));

      // « aucun traceur / publicité / statistiques » : aucune bibliothèque de ce type dans les dépendances
      final pubspec = read('pubspec.yaml').toLowerCase();
      for (final tracker in ['firebase', 'crashlytics', 'analytics', 'sentry', 'admob', 'google_mobile_ads', 'facebook', 'appsflyer', 'adjust', 'mixpanel', 'amplitude', 'posthog', 'bugsnag']) {
        expect(pubspec, isNot(contains(tracker)), reason: 'dépendance "$tracker" : mettre à jour la politique de confidentialité');
      }

      // « aucun accès général à la photothèque / au stockage » : permissions retirées du manifeste
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      for (final permission in ['READ_EXTERNAL_STORAGE', 'READ_MEDIA_IMAGES', 'READ_MEDIA_VIDEO', 'READ_MEDIA_AUDIO']) {
        expect(manifest, contains('android.permission.$permission" tools:node="remove"'), reason: permission);
      }
      expect(manifest, contains('android.permission.INTERNET')); // nécessaire à la sauvegarde Drive en version release
    });

    test('plus aucun texte d\'interface en anglais (l\'application est vendue en France)', () {
      final banned = ['\'My cars\'', '\'New expense\'', '\'Statistics\'', 'Text(\'Export data\')', 'Text(\'Import data\')', 'Text(\'Save\')', 'Text(\'Delete\')', 'Text(\'Account\')', 'Text(\'Settings\')', 'Error: \${', '"N/A"', 'Flutter Demo'];
      final files = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.contains('gen_db_test'));
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final text in banned) {
          expect(source, isNot(contains(text)), reason: '${file.path} : « $text »');
        }
      }
    });

    test('application localisée en français (sélecteur de date, boutons, page des licences)', () {
      final main = read('lib/main.dart');
      expect(main, contains("Locale('fr', 'FR')"));
      expect(main, contains('GlobalMaterialLocalizations.delegate'));
      expect(read('pubspec.yaml'), contains('flutter_localizations'));
    });
  });

  group('génération des pages web', () {
    test('tool/render_legal.dart produit les pages HTML, sans clé résiduelle', () async {
      final out = Directory.systemTemp.createTempSync('legal_site');
      addTearDown(() => out.deleteSync(recursive: true));
      final result = await Process.run('dart', ['run', 'tool/render_legal.dart', out.path]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      for (final name in documents) {
        final html = File('${out.path}/$name.html').readAsStringSync();
        expect(html, contains('<html lang="fr">'));
        expect(html, isNot(contains('{{')));
        expect(html, contains(LegalInfo.publisherName));
      }
      expect(File('${out.path}/index.html').existsSync(), true);
    }, timeout: const Timeout(Duration(minutes: 2)));
  });

  group('licences', () {
    test('la licence du code et l\'avertissement sur l\'icône sont ajoutés à la page des licences', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      registerAppLicenses();
      final entries = await LicenseRegistry.licenses.toList();
      final code = entries.where((e) => e.packages.contains('${LegalInfo.appName} (code source)')).single;
      expect(code.paragraphs.map((p) => p.text).join('\n'), contains('PolyForm Noncommercial License 1.0.0'));
      expect(code.paragraphs.map((p) => p.text).join('\n'), contains('Required Notice: Copyright (C) 2026'));
      final icon = entries.where((e) => e.packages.contains('${LegalInfo.appName} (icône)')).single;
      expect(icon.paragraphs.map((p) => p.text).join(), contains('intelligence artificielle'));
    });
  });

  group('écrans', () {
    Widget app(Widget home) => MaterialApp(
          locale: const Locale('fr', 'FR'),
          supportedLocales: const [Locale('fr', 'FR')],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: home,
        );

    /// Le chargement des documents (fichiers) est de l'E/S réelle : on laisse du temps réel s'écouler entre les images.
    Future<void> settle(WidgetTester tester, {bool Function()? until}) async {
      for (int i = 0; i < 60; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 300));
        if (until != null && until()) return; // on s'arrête dès que la page attendue est affichée
      }
    }

    bool docLoaded() => find.textContaining('Dernière mise à jour', findRichText: true).evaluate().isNotEmpty;

    /// Écran haut : la liste est paresseuse, tout le document doit être construit pour y chercher du texte.
    void tallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('page Informations légales : documents, licences, contact ; bandeau développeur tant que des champs manquent', (tester) async {
      await tester.pumpWidget(app(const LegalPage()));
      for (final label in ['Politique de confidentialité', 'Conditions d\'utilisation', 'Mentions légales', 'Licences des composants', 'Contact', LegalInfo.publisherEmail]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // tests exécutés en mode debug : le bandeau liste les informations obligatoires non renseignées
      expect(kDebugMode, true);
      expect(find.byKey(const ValueKey('legal_missing_banner')), LegalInfo.missingFields.isEmpty ? findsNothing : findsOneWidget);
    });

    testWidgets('un document s\'affiche avec les informations de l\'éditeur substituées', (tester) async {
      tallScreen(tester);
      await tester.pumpWidget(app(LegalDocumentPage(document: LegalDocument.privacy, bundle: FileBundle())));
      await settle(tester, until: docLoaded);
      expect(find.text('Politique de confidentialité'), findsWidgets);
      expect(find.textContaining('uniquement sur votre appareil', findRichText: true), findsWidgets);
      expect(find.textContaining('{{', findRichText: true), findsNothing);
      expect(find.textContaining(LegalInfo.publisherEmail, findRichText: true), findsWidgets);
    });

    for (final document in LegalDocument.values) {
      testWidgets('le hub ouvre « ${document.title} »', (tester) async {
        tallScreen(tester);
        await tester.pumpWidget(app(LegalPage(bundle: FileBundle())));
        await tester.tap(find.text(document.title));
        await settle(tester, until: docLoaded);
        expect(find.byType(LegalDocumentPage), findsOneWidget);
        expect(find.textContaining('Dernière mise à jour', findRichText: true), findsOneWidget);
        expect(find.textContaining('{{', findRichText: true), findsNothing);
      });
    }

    testWidgets('consentement Google Drive : informe, peut être refusé ou accepté', (tester) async {
      bool? result;
      await tester.pumpWidget(app(Builder(builder: (context) => Scaffold(body: Center(child: ElevatedButton(onPressed: () async => result = await showDriveConsentDialog(context), child: const Text('ouvrir')))))));

      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('dossier privé'), findsOneWidget);
      expect(find.textContaining('ne peut ni voir ni modifier vos autres fichiers'), findsOneWidget);
      expect(find.textContaining('aucun accès'), findsOneWidget);
      expect(find.textContaining('myaccount.google.com/permissions'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(result, false);

      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      expect(result, true);
    });

    testWidgets('consentement : lien vers la politique de confidentialité', (tester) async {
      await tester.pumpWidget(app(Builder(builder: (context) => Scaffold(body: Center(child: ElevatedButton(onPressed: () => showDriveConsentDialog(context), child: const Text('ouvrir')))))));
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lire la politique de confidentialité'));
      await settle(tester, until: docLoaded);
      expect(find.byType(LegalDocumentPage), findsOneWidget);
    });
  });
}
