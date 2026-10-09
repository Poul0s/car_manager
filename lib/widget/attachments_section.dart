import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Bloc « Pièces jointes » d'un formulaire (entretien, plein, assurance) : bouton d'ajout,
/// liste des fichiers, ouverture et suppression. Les changements restent dans [draft] jusqu'à
/// l'enregistrement du formulaire.
class AttachmentsSection extends StatelessWidget {
  const AttachmentsSection({super.key, required this.draft, this.label = 'Ajouter des fichiers (PDF, photos...)'});

  final AttachmentDraft draft;
  final String label;

  static IconData iconFor(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
      case 'heic':
        return Icons.image;
      case 'doc':
      case 'docx':
      case 'odt':
      case 'txt':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} Ko';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }

  Future<void> _pickFiles(BuildContext context) async {
    final result = await FilePicker.pickFiles(allowMultiple: true, type: FileType.any);
    if (result == null) return;
    for (final file in result.files) {
      final path = file.path;
      if (path == null) continue;
      if (draft.added.any((p) => p.sourcePath == path)) continue; // déjà ajouté
      draft.addPending(PendingAttachment(sourcePath: path, fileName: file.name, size: file.size));
    }
  }

  Future<void> _open(BuildContext context, Future<bool> Function() open) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await open();
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir ce fichier (aucune application compatible ou fichier introuvable)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<CarProvider>().attachments;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final existing = draft.existing;
        final added = draft.added;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickFiles(context),
              icon: const Icon(Icons.attach_file),
              label: Text(label),
            ),
            if (existing.isNotEmpty || added.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Pièces jointes (${draft.count})', style: Theme.of(context).textTheme.titleSmall),
            ],
            for (final attachment in existing)
              ListTile(
                key: ValueKey('attachment_${attachment.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(iconFor(attachment.fileName)),
                title: Text(attachment.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(formatSize(attachment.size)),
                onTap: () => _open(context, () => service.open(attachment)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Retirer',
                  onPressed: () => draft.markRemoved(attachment),
                ),
              ),
            for (final pending in added)
              ListTile(
                key: ValueKey('pending_${pending.sourcePath}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(iconFor(pending.fileName)),
                title: Text(pending.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${formatSize(pending.size)} · sera ajouté à l\'enregistrement'),
                onTap: () => _open(context, () => service.openPath(pending.sourcePath)),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Annuler l\'ajout',
                  onPressed: () => draft.removePending(pending),
                ),
              ),
          ],
        );
      },
    );
  }
}
