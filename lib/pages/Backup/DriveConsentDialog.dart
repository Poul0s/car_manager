import 'package:car_manager/pages/Legal/LegalPage.dart';
import 'package:flutter/material.dart';

/// Information claire avant la première connexion à Google Drive (transparence RGPD, et exigence de Google pour les
/// applications qui utilisent ses API) : ce qui est envoyé, où, qui y a accès, comment arrêter.
/// Renvoie true si l'utilisateur choisit de continuer.
Future<bool> showDriveConsentDialog(BuildContext context) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sauvegarde sur Google Drive'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('L\'application va vous demander l\'autorisation d\'utiliser son dossier privé dans votre Google Drive.'),
            const SizedBox(height: 12),
            const Text('• Elle ne peut ni voir ni modifier vos autres fichiers.'),
            const Text('• Toutes vos données (voitures, dépenses, assurances, photos, documents) y seront envoyées à chaque sauvegarde.'),
            const Text('• L\'éditeur de l\'application n\'y a aucun accès ; Google traite ces fichiers selon sa propre politique.'),
            const Text('• Vous pouvez arrêter à tout moment (« Se déconnecter de Google ») et révoquer l\'accès sur myaccount.google.com/permissions.'),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => openLegalDocument(ctx, LegalDocument.privacy),
              child: const Text('Lire la politique de confidentialité'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
        ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Continuer')),
      ],
    ),
  );
  return accepted ?? false;
}
