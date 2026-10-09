import 'dart:io';

import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

/// Bloc « Pièces jointes » d'un formulaire (entretien, plein, assurance, réparation) : bouton d'ajout,
/// liste des fichiers, ouverture et suppression. Les changements restent dans [draft] jusqu'à
/// l'enregistrement du formulaire.
///
/// Un même [draft] peut alimenter plusieurs blocs : chacun ne montre que les pièces de son [kind]
/// (fichiers, constat PDF d'une assurance, ou photos affichées en miniatures avec prise de vue).
class AttachmentsSection extends StatelessWidget {
  const AttachmentsSection({
    super.key,
    required this.draft,
    this.kind = AttachmentKind.file,
    this.label = 'Ajouter des fichiers (PDF, photos...)',
  });

  final AttachmentDraft draft;
  final String kind;
  final String label;

  bool get _isPhoto => kind == AttachmentKind.photo;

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

  void _addPending(String path, String name, int size) {
    if (draft.added.any((p) => p.sourcePath == path && p.kind == kind)) return; // déjà ajouté
    draft.addPending(PendingAttachment(sourcePath: path, fileName: name, size: size, kind: kind));
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(allowMultiple: true, type: FileType.any);
    if (result == null) return;
    for (final file in result.files) {
      if (file.path != null) _addPending(file.path!, file.name, file.size);
    }
  }

  Future<void> _pickPhotos(BuildContext context, ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picker = ImagePicker();
      final List<XFile> photos = source == ImageSource.camera
          ? [if (await picker.pickImage(source: ImageSource.camera) case final photo?) photo]
          : await picker.pickMultiImage();
      for (final photo in photos) {
        _addPending(photo.path, photo.name, await photo.length());
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Impossible d\'accéder à l\'appareil photo ou à la galerie')));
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

  void _showPhoto(BuildContext context, File file) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            InteractiveViewer(child: Image.file(file, fit: BoxFit.contain)),
            Positioned(
              right: 0,
              top: 0,
              child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addButtons(BuildContext context) {
    if (!_isPhoto) {
      return ElevatedButton.icon(
        onPressed: _pickFiles,
        icon: const Icon(Icons.attach_file),
        label: Text(label),
      );
    }
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _pickPhotos(context, ImageSource.camera),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Prendre une photo'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _pickPhotos(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Galerie'),
          ),
        ),
      ],
    );
  }

  Widget _photoTile(BuildContext context, {required Widget image, required VoidCallback onRemove, required VoidCallback onTap, Key? key}) {
    return Stack(
      key: key,
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: InkWell(onTap: onTap, child: image),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.close, size: 16, color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<CarProvider>().attachments;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final existing = draft.existingOf(kind);
        final added = draft.addedOf(kind);
        final count = existing.length + added.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _addButtons(context),
            if (count > 0) ...[
              const SizedBox(height: 8),
              Text(_isPhoto ? 'Photos ($count)' : 'Pièces jointes ($count)', style: Theme.of(context).textTheme.titleSmall),
            ],
            if (_isPhoto && count > 0)
              GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 8),
                children: [
                  for (final attachment in existing)
                    FutureBuilder<File?>(
                      key: ValueKey('photo_${attachment.id}'),
                      future: service.fileOf(attachment),
                      builder: (context, snapshot) {
                        final file = snapshot.data;
                        return _photoTile(
                          context,
                          image: file == null
                              ? const ColoredBox(color: Colors.black12, child: Icon(Icons.broken_image))
                              : Image.file(file, fit: BoxFit.cover, cacheWidth: 300),
                          onTap: () => file != null ? _showPhoto(context, file) : null,
                          onRemove: () => draft.markRemoved(attachment),
                        );
                      },
                    ),
                  for (final pending in added)
                    _photoTile(
                      context,
                      key: ValueKey('pending_${pending.sourcePath}'),
                      image: Image.file(File(pending.sourcePath), fit: BoxFit.cover, cacheWidth: 300),
                      onTap: () => _showPhoto(context, File(pending.sourcePath)),
                      onRemove: () => draft.removePending(pending),
                    ),
                ],
              ),
            if (!_isPhoto) ...[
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
          ],
        );
      },
    );
  }
}
