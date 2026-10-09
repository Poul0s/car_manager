import 'dart:io';

import 'package:car_manager/database.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Fichier choisi par l'utilisateur mais pas encore copié dans le stockage de l'application
/// (il ne l'est qu'à l'enregistrement du formulaire).
class PendingAttachment {
  final String sourcePath;
  final String fileName;
  final int size;
  final String kind; // AttachmentKind.*

  const PendingAttachment({required this.sourcePath, required this.fileName, required this.size, this.kind = AttachmentKind.file});
}

/// État des pièces jointes d'un formulaire : celles déjà enregistrées, celles à ajouter
/// et celles à supprimer. Rien n'est écrit tant que [AttachmentService.commit] n'est pas appelé,
/// donc annuler le formulaire ne laisse aucun fichier derrière.
class AttachmentDraft extends ChangeNotifier {
  List<Attachment> _existing = [];
  final List<PendingAttachment> _added = [];
  final Set<int> _removedIds = {};

  /// Pièces déjà enregistrées (hors celles retirées), éventuellement filtrées par [kind].
  List<Attachment> existingOf([String? kind]) =>
      _existing.where((a) => !_removedIds.contains(a.id) && (kind == null || a.kind == kind)).toList();
  List<PendingAttachment> addedOf([String? kind]) =>
      _added.where((a) => kind == null || a.kind == kind).toList();

  List<Attachment> get existing => existingOf();
  List<PendingAttachment> get added => List.unmodifiable(_added);
  Set<int> get removedIds => Set.unmodifiable(_removedIds);
  int get count => existing.length + _added.length;
  int countOf(String kind) => existingOf(kind).length + addedOf(kind).length;
  bool get hasChanges => _added.isNotEmpty || _removedIds.isNotEmpty;

  void setExisting(List<Attachment> attachments) {
    _existing = attachments;
    notifyListeners();
  }

  void addPending(PendingAttachment attachment) {
    _added.add(attachment);
    notifyListeners();
  }

  void removePending(PendingAttachment attachment) {
    _added.remove(attachment);
    notifyListeners();
  }

  void markRemoved(Attachment attachment) {
    _removedIds.add(attachment.id);
    notifyListeners();
  }
}

class AttachmentService {
  final AppDatabase _db;
  final Directory? _baseDir;
  int _counter = 0;

  /// [baseDir] permet de rediriger le stockage (tests) ; par défaut `<documents>/attachments`.
  AttachmentService(this._db, {Directory? baseDir}) : _baseDir = baseDir;

  Future<Directory> get directory async {
    final dir = _baseDir ?? Directory('${(await getApplicationDocumentsDirectory()).path}/attachments');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<Attachment>> forTransaction(int transactionId) {
    return (_db.select(_db.attachments)
      ..where((a) => a.transactionId.equals(transactionId))
      ..orderBy([(a) => OrderingTerm.asc(a.addedAt), (a) => OrderingTerm.asc(a.id)])).get();
  }

  Future<List<Attachment>> forInsurance(int insuranceId) {
    return (_db.select(_db.attachments)
      ..where((a) => a.insuranceId.equals(insuranceId))
      ..orderBy([(a) => OrderingTerm.asc(a.addedAt), (a) => OrderingTerm.asc(a.id)])).get();
  }

  /// Toutes les pièces jointes d'une voiture (transactions + assurances), à lire AVANT de la supprimer.
  Future<List<Attachment>> forCar(int carId) async {
    final byTransaction = await (_db.select(_db.attachments).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.attachments.transactionId))
    ])..where(_db.transactions.carId.equals(carId))).map((row) => row.readTable(_db.attachments)).get();
    final byInsurance = await (_db.select(_db.attachments).join([
      innerJoin(_db.insurance, _db.insurance.id.equalsExp(_db.attachments.insuranceId))
    ])..where(_db.insurance.carId.equals(carId))).map((row) => row.readTable(_db.attachments)).get();
    return [...byTransaction, ...byInsurance];
  }

  /// Nom de fichier sûr (sans séparateur de chemin ni caractère exotique).
  static String sanitizeFileName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^\w.\-]+', unicode: true), '_');
    final trimmed = cleaned.length > 80 ? cleaned.substring(cleaned.length - 80) : cleaned;
    return trimmed.isEmpty ? 'fichier' : trimmed;
  }

  String _newStoredName(String fileName) {
    _counter++;
    return '${DateTime.now().microsecondsSinceEpoch}_${_counter}_${sanitizeFileName(fileName)}';
  }

  Future<Attachment> _insertRow({
    required String fileName,
    required String storedName,
    required int size,
    required DateTime addedAt,
    String kind = AttachmentKind.file,
    int? transactionId,
    int? insuranceId,
  }) {
    assert((transactionId == null) != (insuranceId == null), 'une pièce jointe dépend d\'une transaction OU d\'une assurance');
    return _db.into(_db.attachments).insertReturning(AttachmentsCompanion.insert(
      transactionId: Value(transactionId),
      insuranceId: Value(insuranceId),
      fileName: fileName,
      storedName: storedName,
      size: size,
      addedAt: addedAt,
      kind: Value(kind),
    ));
  }

  /// Copie [source] dans le stockage et enregistre la ligne correspondante.
  Future<Attachment> addFile(PendingAttachment source, {int? transactionId, int? insuranceId}) async {
    final dir = await directory;
    final storedName = _newStoredName(source.fileName);
    final stored = await File(source.sourcePath).copy('${dir.path}/$storedName');
    try {
      return await _insertRow(
        fileName: source.fileName,
        storedName: storedName,
        size: await stored.length(),
        addedAt: DateTime.now(),
        kind: source.kind,
        transactionId: transactionId,
        insuranceId: insuranceId,
      );
    } catch (_) {
      await stored.delete();
      rethrow;
    }
  }

  /// Variante pour l'import : le contenu vient d'une archive.
  Future<Attachment> addBytes(Uint8List bytes, String fileName, {int? transactionId, int? insuranceId, DateTime? addedAt, String kind = AttachmentKind.file}) async {
    final dir = await directory;
    final storedName = _newStoredName(fileName);
    final stored = File('${dir.path}/$storedName');
    await stored.writeAsBytes(bytes, flush: true);
    try {
      return await _insertRow(
        fileName: fileName,
        storedName: storedName,
        size: bytes.length,
        addedAt: addedAt ?? DateTime.now(),
        kind: kind,
        transactionId: transactionId,
        insuranceId: insuranceId,
      );
    } catch (_) {
      await stored.delete();
      rethrow;
    }
  }

  /// Applique le brouillon d'un formulaire à la transaction ou à l'assurance enregistrée :
  /// supprime les pièces retirées et copie les nouvelles.
  Future<void> commit(AttachmentDraft draft, {int? transactionId, int? insuranceId}) async {
    if (!draft.hasChanges) return;

    if (draft.removedIds.isNotEmpty) {
      final removed = await (_db.select(_db.attachments)..where((a) => a.id.isIn(draft.removedIds))).get();
      await (_db.delete(_db.attachments)..where((a) => a.id.isIn(draft.removedIds))).go();
      await deleteStoredFiles(removed);
    }
    for (final pending in draft.added) {
      await addFile(pending, transactionId: transactionId, insuranceId: insuranceId);
    }
  }

  Future<File?> fileOf(Attachment attachment) async {
    final file = File('${(await directory).path}/${attachment.storedName}');
    return await file.exists() ? file : null;
  }

  /// Ouvre la pièce jointe dans l'application externe adaptée. Renvoie false si impossible.
  Future<bool> open(Attachment attachment) async {
    final file = await fileOf(attachment);
    if (file == null) return false;
    final result = await OpenFilex.open(file.path);
    return result.type == ResultType.done;
  }

  /// Ouvre un fichier quelconque (pièce jointe pas encore enregistrée).
  Future<bool> openPath(String path) async {
    final result = await OpenFilex.open(path);
    return result.type == ResultType.done;
  }

  Future<void> deleteStoredFiles(Iterable<Attachment> attachments) async {
    for (final attachment in attachments) {
      final file = await fileOf(attachment);
      if (file != null) {
        try {
          await file.delete();
        } catch (e) {
          if (kDebugMode) print('Cannot delete attachment file ${attachment.storedName}: $e');
        }
      }
    }
  }

  /// Supprime les fichiers du stockage qui n'ont plus de ligne en base
  /// (suppression en cascade d'une transaction, d'une assurance ou d'une voiture, import interrompu...).
  /// À lancer au démarrage, jamais pendant un import.
  Future<int> cleanupOrphans() async {
    final dir = await directory;
    final known = (await _db.select(_db.attachments).get()).map((a) => a.storedName).toSet();
    int deleted = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        final name = entity.uri.pathSegments.last;
        if (!known.contains(name)) {
          try {
            await entity.delete();
            deleted++;
          } catch (_) {}
        }
      }
    }
    return deleted;
  }
}
