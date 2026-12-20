import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';

/// Version du format d'export.
///  - 1 : un simple fichier JSON (sans pièces jointes)
///  - 2 : archive zip = `data.json` + dossier `attachments/` (une entrée par pièce jointe)
///  - 3 : + réparations (`repairItems`), type des pièces jointes, infos de constat des assurances
///        (toutes ces clés sont facultatives à la lecture)
///  - 4 : + covoiturages (transaction de type `carpooling`, détails dans la transaction)
///  - 5 : + primes essence (`fuelAllowances`) et leurs versements (transaction de type `fuel_allowance`)
///  - 6 : + bonus (transaction de type `bonus`, détails dans la transaction)
///  - 7 : + `fuel.generated` (plein ajouté par la régularisation ; absent = saisi à la main)
const int exportFormatVersion = 7;
const String _dataFileName = 'data.json';
const String _attachmentsDir = 'attachments/';

/// Pièce jointe telle que lue dans un export (les champs inexploitables sont ignorés à la lecture).
class ImportedAttachment {
  final int? transactionId;
  final int? insuranceId;
  final String fileName;
  final String storedName; // nom de l'entrée dans l'archive, sous attachments/
  final DateTime? addedAt;
  final String kind;

  const ImportedAttachment({this.transactionId, this.insuranceId, required this.fileName, required this.storedName, this.addedAt, this.kind = AttachmentKind.file});

  static ImportedAttachment? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final fileName = raw['fileName'];
    final storedName = raw['storedName'];
    if (fileName is! String || storedName is! String || fileName.isEmpty || storedName.isEmpty) return null;
    final transactionId = raw['transactionId'];
    final insuranceId = raw['insuranceId'];
    if ((transactionId is int) == (insuranceId is int)) return null; // exactement un des deux

    final rawDate = raw['addedAt'];
    DateTime? addedAt;
    if (rawDate is int) {
      addedAt = DateTime.fromMillisecondsSinceEpoch(rawDate);
    } else if (rawDate is String) {
      addedAt = DateTime.tryParse(rawDate);
    }
    return ImportedAttachment(
      transactionId: transactionId is int ? transactionId : null,
      insuranceId: insuranceId is int ? insuranceId : null,
      fileName: fileName,
      storedName: storedName,
      addedAt: addedAt,
      // exports antérieurs à la v3 : pas de type ; type inconnu : fichier simple
      kind: const {AttachmentKind.file, AttachmentKind.photo, AttachmentKind.claim}.contains(raw['kind']) ? raw['kind'] as String : AttachmentKind.file,
    );
  }
}

/// Archive d'export prête à être enregistrée, avec l'empreinte de son contenu :
/// deux exports de données identiques ont la même empreinte (même si les dates du zip diffèrent).
class ExportBundle {
  final Uint8List bytes;
  final String fingerprint;

  const ExportBundle(this.bytes, this.fingerprint);
}

/// Résumé d'un import, pour informer l'utilisateur.
class ImportResult {
  final int cars;
  final int transactions;
  final int insurances;
  final int attachments;
  final int skippedAttachments;
  final List<int> replacedInsuranceIds; // mode « remplacer » : assurances supprimées (pour annuler leurs rappels)

  const ImportResult({
    this.cars = 0,
    this.transactions = 0,
    this.insurances = 0,
    this.attachments = 0,
    this.skippedAttachments = 0,
    this.replacedInsuranceIds = const [],
  });
}

class ExportFormat {
  List<Car> cars;
  List<TransactionWithDetails> transactions;
  List<InsuranceData> insurances;
  List<RepairItem> repairItems;
  List<FuelAllowance> fuelAllowances;
  List<Attachment> attachments; // export : pièces jointes dont le fichier existe
  List<ImportedAttachment> importedAttachments = []; // import : métadonnées lues

  ExportFormat({
    required this.cars,
    required this.transactions,
    required this.insurances,
    this.repairItems = const [],
    this.fuelAllowances = const [],
    this.attachments = const [],
  });

  ExportFormat.fromJson(Map<String, dynamic> json)
    : cars = (json['cars'] as List).map((e) => Car.fromJson(e)).toList(),
      transactions = (json['transactions'] as List).map((e) => TransactionWithDetails.fromJson(e)).toList(),
      insurances = _parseInsurances(json['insurances']),
      repairItems = _parseRepairItems(json['repairItems']),
      fuelAllowances = _parseFuelAllowances(json['fuelAllowances']),
      attachments = const [],
      importedAttachments = _parseAttachments(json['attachments']);

  /// Lit les assurances d'un export en tolérant les anciens formats
  /// (liste absente, colonnes company / type / renewalPrice manquantes, valeurs nulles).
  /// Une entrée inexploitable (sans id, voiture ou date de début) est ignorée plutôt que de faire échouer l'import.
  static List<InsuranceData> _parseInsurances(dynamic raw) {
    if (raw is! List) return [];

    final result = <InsuranceData>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final json = Map<String, dynamic>.from(entry);

      if (json['id'] == null || json['carId'] == null || json['firstPayment'] == null) continue;

      json['company'] = (json['company'] ?? '').toString().trim();
      json['type'] = (json['type'] ?? '').toString().trim();
      if ((json['company'] as String).length > 32) json['company'] = (json['company'] as String).substring(0, 32);
      if ((json['type'] as String).length > 32) json['type'] = (json['type'] as String).substring(0, 32);
      json['price'] ??= 0.0;
      json['active'] ??= true;

      try {
        result.add(InsuranceData.fromJson(json));
      } catch (_) {
        // entrée corrompue : on l'ignore
      }
    }
    return result;
  }

  /// Lignes de réparation : champs manquants remplacés par des valeurs par défaut,
  /// entrée sans id ni transaction ignorée.
  static List<RepairItem> _parseRepairItems(dynamic raw) {
    if (raw is! List) return [];
    final result = <RepairItem>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final json = Map<String, dynamic>.from(entry);
      if (json['id'] == null || json['transactionId'] == null) continue;
      json['label'] = (json['label'] ?? 'Poste').toString();
      if ((json['label'] as String).length > 128) json['label'] = (json['label'] as String).substring(0, 128);
      json['price'] ??= 0.0;
      json['paid'] ??= true;
      try {
        result.add(RepairItem.fromJson(json));
      } catch (_) {
        // entrée corrompue : on l'ignore
      }
    }
    return result;
  }

  /// Primes essence : un export sans cette clé (version < 5) donne une liste vide ; une entrée sans id, voiture,
  /// montant ou date de début est ignorée ; l'intitulé trop long est tronqué.
  static List<FuelAllowance> _parseFuelAllowances(dynamic raw) {
    if (raw is! List) return [];
    final result = <FuelAllowance>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final json = Map<String, dynamic>.from(entry);
      if (json['id'] == null || json['carId'] == null || json['amount'] == null || json['firstPayment'] == null) continue;
      json['label'] = (json['label'] ?? '').toString().trim();
      if ((json['label'] as String).length > 32) json['label'] = (json['label'] as String).substring(0, 32);
      try {
        result.add(FuelAllowance.fromJson(json));
      } catch (_) {
        // entrée corrompue : on l'ignore
      }
    }
    return result;
  }

  static List<ImportedAttachment> _parseAttachments(dynamic raw) {
    if (raw is! List) return [];
    return raw.map(ImportedAttachment.tryParse).whereType<ImportedAttachment>().toList();
  }

  Map<String, dynamic> toJson() => {
    'cars': cars.map((e) => e.toJson()).toList(),
    'transactions': transactions.map((e) => e.toJson()).toList(),
    'insurances': insurances.map((e) => e.toJson()).toList(),
    'repairItems': repairItems.map((e) => e.toJson()).toList(),
    'fuelAllowances': fuelAllowances.map((e) => e.toJson()).toList(),
    'attachments': attachments.map((e) => e.toJson()).toList(),
    'version': exportFormatVersion // a incrementer a chaque changement majeur de formattage
  };
}

class ExportService {
  final AppDatabase _db;
  final CarService  _carService;
  final AttachmentService _attachmentService;

  ExportService(this._db, this._carService, this._attachmentService);

  /// Construit l'archive d'export (zip : data.json + attachments/...).
  Future<Uint8List> buildExportArchive() async => (await buildExportBundle()).bytes;

  /// Comme [buildExportArchive], avec l'empreinte du contenu.
  Future<ExportBundle> buildExportBundle() async {
    final ExportFormat exportData = await _db.transaction(() async {
      final cars = await _carService.getAllCars();
      final transactions = await _carService.getCarTransactions(null);
      final insurances = await _db.select(_db.insurance).get();
      final repairItems = await _db.select(_db.repairItems).get();
      final fuelAllowances = await _db.select(_db.fuelAllowances).get();
      final attachments = await _db.select(_db.attachments).get();

      return ExportFormat(
        cars: cars,
        transactions: transactions,
        insurances: insurances,
        repairItems: repairItems,
        fuelAllowances: fuelAllowances,
        attachments: attachments,
      );
    });

    final archive = Archive();
    final List<Attachment> exportedAttachments = [];
    for (final attachment in exportData.attachments) {
      final file = await _attachmentService.fileOf(attachment);
      if (file == null) continue; // fichier disparu : on n'exporte pas une référence cassée
      archive.addFile(ArchiveFile.bytes('$_attachmentsDir${attachment.storedName}', await file.readAsBytes()));
      exportedAttachments.add(attachment);
    }
    exportData.attachments = exportedAttachments;

    final dataBytes = utf8.encode(jsonEncode(exportData.toJson()));
    archive.addFile(ArchiveFile.bytes(_dataFileName, dataBytes));
    // data.json décrit toutes les données et les pièces jointes (id, nom, taille) : il suffit à détecter un changement
    return ExportBundle(ZipEncoder().encodeBytes(archive), sha256.convert(dataBytes).toString());
  }

  Future<void> exportData() async {
    const String exportFileName = 'car_manager_export.zip';

    final Uint8List fileData = await buildExportArchive();
    await FilePicker.saveFile(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      fileName: exportFileName,
      bytes: fileData
    );
  }

  /// [replaceExisting] : mode restauration, remplace toutes les données actuelles au lieu de s'y ajouter.
  Future<ImportResult?> importData({bool replaceExisting = false}) async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'json'],
      allowMultiple: false
    );

    if (result != null && result.count == 1) {
      final bytes = await File(result.files.single.path!).readAsBytes();
      return importFromBytes(bytes, replaceExisting: replaceExisting);
    }
    return null;
  }

  static bool _isZip(Uint8List bytes) => bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B; // "PK"

  /// Importe un export : archive zip (format 2) ou ancien fichier JSON seul (format 1, sans pièces jointes).
  ///
  /// Avec [replaceExisting], les données actuelles sont supprimées puis remplacées par celles de l'export,
  /// dans la même transaction : si l'import échoue, rien n'est perdu.
  Future<ImportResult> importFromBytes(Uint8List bytes, {bool replaceExisting = false}) async {
    final Map<String, ArchiveFile> archiveFiles = {};
    final String jsonString;

    if (_isZip(bytes)) {
      final archive = ZipDecoder().decodeBytes(bytes);
      for (final file in archive) {
        if (file.isFile) archiveFiles[file.name] = file;
      }
      final dataFile = archiveFiles[_dataFileName];
      if (dataFile == null) {
        throw const FormatException('Archive invalide : data.json introuvable');
      }
      jsonString = utf8.decode(dataFile.readBytes()!);
    } else {
      jsonString = utf8.decode(bytes);
    }

    final Map<String, dynamic> jsonData = jsonDecode(jsonString);
    final ExportFormat importData = ExportFormat.fromJson(jsonData);

    final Map<int, int> mapIdCar = {};
    final Map<int, int> mapIdInsurance = {};
    final Map<int, int> mapIdFuelAllowance = {};
    final Map<int, int> mapIdTransaction = {};
    final List<Attachment> storedAttachments = [];
    // lus avant la transaction : après elle, la cascade aura supprimé les lignes
    final List<Attachment> replacedAttachments = replaceExisting ? await _db.select(_db.attachments).get() : [];
    final List<int> replacedInsuranceIds = replaceExisting ? (await _db.select(_db.insurance).get()).map((i) => i.id).toList() : [];
    int importedTransactions = 0;
    int skippedAttachments = 0;

    try {
      await _db.transaction(() async {

        if (replaceExisting) {
          // supprimer les voitures supprime en cascade transactions, détails, assurances, pièces jointes, réparations
          await _db.delete(_db.cars).go();
          await (_db.delete(_db.metadatas)..where((m) => m.key.like('insuranceReminder_%') | m.key.equals('insuranceLastCheck') | m.key.equals('fuelAllowanceLastCheck'))).go();
        }

        for (Car car in importData.cars) {
          final int id = await _db.into(_db.cars).insert(car.toCompanion(true).copyWith(id: Value.absent()));
          mapIdCar[car.id] = id;
        }

        for (InsuranceData insurance in importData.insurances) {
          final int? newCarId = mapIdCar[insurance.carId];

          if (newCarId != null) {
            final int id = await _db.into(_db.insurance).insert(insurance.toCompanion(true).copyWith(carId: Value(newCarId), id: Value.absent()));
            mapIdInsurance[insurance.id] = id;
          }
        }

        for (FuelAllowance allowance in importData.fuelAllowances) {
          final int? newCarId = mapIdCar[allowance.carId];

          if (newCarId != null) {
            final int id = await _db.into(_db.fuelAllowances).insert(allowance.toCompanion(true).copyWith(carId: Value(newCarId), id: Value.absent()));
            mapIdFuelAllowance[allowance.id] = id;
          }
        }

        for (TransactionWithDetails transaction in importData.transactions) {
          final int? newCarId = mapIdCar[transaction.transaction.carId];

          if (newCarId != null) {
            final transactionCompanion = transaction.transaction.toCompanion(true).copyWith(carId: Value(newCarId), id: Value.absent());
            final int newTransactionId = await _db.into(_db.transactions).insert(transactionCompanion);
            mapIdTransaction[transaction.transaction.id] = newTransactionId;
            importedTransactions++;

            // ... complete transaction
            if (transaction is FuelTransaction) {
              final fuelCompanion = transaction.fuel.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.fuelHistory).insert(fuelCompanion);
            } else if (transaction is MaintenanceTransaction) {
              final maintenanceCompanion = transaction.maintenance.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.maintenances).insert(maintenanceCompanion);
            } else if (transaction is InsuranceTransaction) {
              if (mapIdInsurance.containsKey(transaction.insurance.insuranceId)) {
                final insuranceCompanion = transaction.insurance.toCompanion(true).copyWith(transactionId: Value(newTransactionId), insuranceId: Value(mapIdInsurance[transaction.insurance.insuranceId]));
                await _db.into(_db.insuranceHistory).insert(insuranceCompanion);
              }
            } else if (transaction is BonusTransaction) {
              final bonusCompanion = transaction.bonus.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.bonuses).insert(bonusCompanion);
            } else if (transaction is FuelAllowanceTransaction) {
              final newAllowanceId = mapIdFuelAllowance[transaction.allowance.allowanceId];
              if (newAllowanceId != null) {
                final historyCompanion = transaction.allowance.toCompanion(true).copyWith(transactionId: Value(newTransactionId), allowanceId: Value(newAllowanceId));
                await _db.into(_db.fuelAllowanceHistory).insert(historyCompanion);
              }
            } else if (transaction is CarpoolTransaction) {
              final carpoolCompanion = transaction.carpool.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.carpoolings).insert(carpoolCompanion);
            } else if (transaction is RepairTransaction) {
              final repairCompanion = transaction.repair.toCompanion(true).copyWith(transactionId: Value(newTransactionId));
              await _db.into(_db.repairs).insert(repairCompanion);
            } else if (transaction is RawTransaction) {
              // nothing to do
            } else {
              // Handle unknown transaction type
            }
          }
          // throw Exception('rollback import data');
        }

        for (final item in importData.repairItems) {
          final int? newTransactionId = mapIdTransaction[item.transactionId];
          if (newTransactionId != null) {
            await _db.into(_db.repairItems).insert(item.toCompanion(true).copyWith(transactionId: Value(newTransactionId), id: Value.absent()));
          }
        }

        for (final attachment in importData.importedAttachments) {
          final int? newTransactionId = attachment.transactionId == null ? null : mapIdTransaction[attachment.transactionId];
          final int? newInsuranceId = attachment.insuranceId == null ? null : mapIdInsurance[attachment.insuranceId];
          final file = archiveFiles['$_attachmentsDir${attachment.storedName}'];
          final fileBytes = file?.readBytes();

          // parent non importé, ou fichier absent de l'archive : on ignore cette pièce jointe
          if ((newTransactionId == null && newInsuranceId == null) || fileBytes == null) {
            skippedAttachments++;
            continue;
          }
          storedAttachments.add(await _attachmentService.addBytes(
            fileBytes,
            attachment.fileName,
            transactionId: newTransactionId,
            insuranceId: newInsuranceId,
            addedAt: attachment.addedAt,
            kind: attachment.kind,
          ));
        }
      });
    } catch (_) {
      // la base est revenue en arrière : on retire les fichiers déjà écrits
      await _attachmentService.deleteStoredFiles(storedAttachments);
      rethrow;
    }

    // import réussi : les fichiers des anciennes données ne servent plus
    await _attachmentService.deleteStoredFiles(replacedAttachments);

    return ImportResult(
      replacedInsuranceIds: replacedInsuranceIds,
      cars: mapIdCar.length,
      transactions: importedTransactions,
      insurances: mapIdInsurance.length,
      attachments: storedAttachments.length,
      skippedAttachments: skippedAttachments,
    );
  }

}
