import 'package:car_manager/database.dart';
import 'package:car_manager/gen_db_test.dart';
import 'package:car_manager/fuel_analysis.dart';
import 'package:car_manager/fuelAllowanceManager.dart';
import 'package:car_manager/insuranceManager.dart';
import 'package:car_manager/notifications.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:car_manager/services/backup/backup_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

class CarProvider extends ChangeNotifier {
  final AppDatabase _db;
  final CarService _carService;

  List<Car> _cars = [];
  bool _isLoading = true;

  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  int get numberOfCars => _cars.length;
  AppDatabase get db => _db;
  CarService get reader => _carService;
  final AttachmentService attachments;
  late final ExportService exportService = ExportService(_db, _carService, attachments);
  final BackupService? _backupOverride;
  late final BackupService backup = _backupOverride ?? BackupService(exportService);

  CarProvider(this._db, this._carService, {AttachmentService? attachmentService, BackupService? backupService})
      : attachments = attachmentService ?? AttachmentService(_db),
        _backupOverride = backupService {
    _loadData();
  }

  Future<void> _loadData() async {
    // _isLoading = true; // todo a gerer maybe ?
    // notifyListeners();
    _cars = await _carService.getAllCars();
    _isLoading = false;
    notifyListeners(); // ← notifie les widgets qui écoutent
  }

  Future<void> addDebugCar() async {
    await gen_db_test(_db);
    _cars = await _db.select(_db.cars).get();
    notifyListeners();
  }

  Future<void> addCar(CarsCompanion car) async {
    Car newCar = await _db.into(_db.cars).insertReturning(car);
    _cars.add(newCar);
    notifyListeners();
  }

  Future<void> updateCar(Car car) async {
    await _db.update(_db.cars).replace(car);
    int index = _cars.indexWhere((c) => c.id == car.id);
    if (index != -1) {
      _cars[index] = car;
    }
    notifyListeners();
  }

  Future<void> deleteCar(int id) async {
    final files = await attachments.forCar(id); // à lire avant : la cascade supprime les lignes
    await (_db.delete(_db.cars)..where((c) => c.id.equals(id))).go();
    await attachments.deleteStoredFiles(files);
    _cars.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<bool> addFuelEntry(int carId, TransactionsCompanion transaction, FuelHistoryCompanion fuelHistory, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!)) {
        error = true;
      } else {
        final transactionId = await _db.into(_db.transactions).insert(transaction);
        await _db.into(_db.fuelHistory).insert(fuelHistory.copyWith(transactionId: Value(transactionId)));
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }
  Future<bool> updateFuelEntry(int transactionId, TransactionsCompanion transaction, FuelHistoryCompanion fuelHistory, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!, exceptTransactionId: transactionId)) {
        error = true;
      } else {
        await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
        await _db.update(_db.fuelHistory).replace(fuelHistory.copyWith(transactionId: Value(transactionId)));
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }

  /// Régularisation : ajoute les pleins oubliés (voir [MissingFuelGap.fills]), marqués « générés ».
  /// Tout ou rien : si l'un d'eux contredit un relevé de compteur existant (date / kilométrage), aucun n'est ajouté
  /// et le résultat est `true` (erreur), comme pour une saisie manuelle.
  Future<bool> addGeneratedFuelEntries(int carId, List<ProposedFill> fills) async {
    bool error = false;
    await _db.transaction(() async {
      for (final fill in fills) {
        if (await checkDateMileageCorrect(carId, fill.date, fill.km)) {
          error = true;
          return;
        }
      }
      for (final fill in fills) {
        final transactionId = await _db.into(_db.transactions).insert(TransactionsCompanion(
          carId: Value(carId),
          date: Value(fill.date),
          price: Value(fill.price),
          category: const Value('fuel'),
          kilometers: Value(fill.km),
        ));
        await _db.into(_db.fuelHistory).insert(FuelHistoryCompanion(
          transactionId: Value(transactionId),
          fuelAmount: Value(fill.liters),
          tankFull: const Value(true),
          generated: const Value(true),
        ));
      }
    });
    notifyListeners();
    return error;
  }

  Future<bool> addMaintenanceEntry(int carId, TransactionsCompanion transaction, MaintenancesCompanion maintenance, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!)) {
        error = true;
      } else {
        final transactionId = await _db.into(_db.transactions).insert(transaction);
        await _db.into(_db.maintenances).insert(maintenance.copyWith(transactionId: Value(transactionId)));
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }
  Future<bool> updateMaintenanceEntry(int transactionId, TransactionsCompanion transaction, MaintenancesCompanion maintenance, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!, exceptTransactionId: transactionId)) {
        error = true;
      } else {
        await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
        await _db.update(_db.maintenances).replace(maintenance.copyWith(transactionId: Value(transactionId)));
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }

  Future<bool> addRepairEntry(int carId, TransactionsCompanion transaction, RepairsCompanion repair, List<RepairItemsCompanion> items, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!)) {
        error = true;
      } else {
        final transactionId = await _db.into(_db.transactions).insert(transaction);
        await _db.into(_db.repairs).insert(repair.copyWith(transactionId: Value(transactionId)));
        for (final item in items) {
          await _db.into(_db.repairItems).insert(item.copyWith(transactionId: Value(transactionId), id: const Value.absent()));
        }
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }
  Future<bool> updateRepairEntry(int transactionId, TransactionsCompanion transaction, RepairsCompanion repair, List<RepairItemsCompanion> items, {AttachmentDraft? attachmentDraft}) async {
    bool error = false;
    await _db.transaction(() async {
      if (transaction.kilometers.value != null && await checkDateMileageCorrect(transaction.carId.value, transaction.date.value, transaction.kilometers.value!, exceptTransactionId: transactionId)) {
        error = true;
      } else {
        await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
        await _db.update(_db.repairs).replace(repair.copyWith(transactionId: Value(transactionId)));
        // les lignes sont réécrites en bloc : l'état du formulaire fait foi
        await (_db.delete(_db.repairItems)..where((i) => i.transactionId.equals(transactionId))).go();
        for (final item in items) {
          await _db.into(_db.repairItems).insert(item.copyWith(transactionId: Value(transactionId), id: const Value.absent()));
        }
        if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
      }
    });
    notifyListeners();
    return error;
  }

  Future<void> addCarpoolEntry(TransactionsCompanion transaction, CarpoolingsCompanion carpool) async {
    await _db.transaction(() async {
      final transactionId = await _db.into(_db.transactions).insert(transaction);
      await _db.into(_db.carpoolings).insert(carpool.copyWith(transactionId: Value(transactionId)));
    });
    notifyListeners();
  }

  Future<void> updateCarpoolEntry(int transactionId, TransactionsCompanion transaction, CarpoolingsCompanion carpool) async {
    await _db.transaction(() async {
      await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
      await _db.update(_db.carpoolings).replace(carpool.copyWith(transactionId: Value(transactionId)));
    });
    notifyListeners();
  }

  Future<void> addBonusEntry(TransactionsCompanion transaction, BonusesCompanion bonus, {AttachmentDraft? attachmentDraft}) async {
    await _db.transaction(() async {
      final transactionId = await _db.into(_db.transactions).insert(transaction);
      await _db.into(_db.bonuses).insert(bonus.copyWith(transactionId: Value(transactionId)));
      if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
    });
    notifyListeners();
  }

  Future<void> updateBonusEntry(int transactionId, TransactionsCompanion transaction, BonusesCompanion bonus, {AttachmentDraft? attachmentDraft}) async {
    await _db.transaction(() async {
      await _db.update(_db.transactions).replace(transaction.copyWith(id: Value(transactionId)));
      await _db.update(_db.bonuses).replace(bonus.copyWith(transactionId: Value(transactionId)));
      if (attachmentDraft != null) await attachments.commit(attachmentDraft, transactionId: transactionId);
    });
    notifyListeners();
  }

  // ─── Prime essence ─────────────────────────────────────────────

  Future<int> addFuelAllowance(FuelAllowancesCompanion allowance) async {
    final id = await _db.into(_db.fuelAllowances).insert(allowance);
    await refreshFuelAllowanceTransactions(_db);
    notifyListeners();
    return id;
  }

  Future<void> updateFuelAllowance(int allowanceId, FuelAllowancesCompanion allowance) async {
    await _db.update(_db.fuelAllowances).replace(allowance.copyWith(id: Value(allowanceId)));
    await refreshFuelAllowanceTransactions(_db);
    notifyListeners();
  }

  /// Supprime la prime et tous ses versements.
  Future<void> deleteFuelAllowance(int allowanceId) async {
    await _db.transaction(() async {
      final history = await (_db.select(_db.fuelAllowanceHistory)..where((h) => h.allowanceId.equals(allowanceId))).get();
      for (final row in history) {
        await (_db.delete(_db.transactions)..where((t) => t.id.equals(row.transactionId))).go();
      }
      await (_db.delete(_db.fuelAllowances)..where((a) => a.id.equals(allowanceId))).go();
    });
    notifyListeners();
  }

  /// Arrête la prime : plus aucun versement après [lastPayment] (inclus).
  /// Avec [deleteLaterPayments], les versements déjà générés après cette date (arrêt à une date passée) sont supprimés ;
  /// sinon ils restent. Renvoie le nombre de versements supprimés.
  Future<int> stopFuelAllowance(int allowanceId, DateTime lastPayment, {bool deleteLaterPayments = false}) async {
    final lastDay = DateUtils.dateOnly(lastPayment);
    int deleted = 0;
    await _db.transaction(() async {
      await (_db.update(_db.fuelAllowances)..where((a) => a.id.equals(allowanceId)))
          .write(FuelAllowancesCompanion(lastPayment: Value(lastDay)));
      if (deleteLaterPayments) {
        final rows = await (_db.select(_db.fuelAllowanceHistory).join([
          innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelAllowanceHistory.transactionId))
        ])..where(_db.fuelAllowanceHistory.allowanceId.equals(allowanceId))).get();
        for (final row in rows) {
          final transaction = row.readTable(_db.transactions);
          if (DateUtils.dateOnly(transaction.date).isAfter(lastDay)) {
            await (_db.delete(_db.transactions)..where((t) => t.id.equals(transaction.id))).go();
            deleted++;
          }
        }
      }
    });
    notifyListeners();
    return deleted;
  }

  /// Reprend une prime arrêtée : supprime la date de fin et génère les versements manquants depuis l'arrêt.
  Future<void> resumeFuelAllowance(int allowanceId) async {
    await (_db.update(_db.fuelAllowances)..where((a) => a.id.equals(allowanceId)))
        .write(const FuelAllowancesCompanion(lastPayment: Value(null)));
    await refreshFuelAllowanceTransactions(_db);
    notifyListeners();
  }

  /// Modifie le montant d'un versement. Avec [applyToFuture], ce montant devient aussi celui des prochains versements.
  Future<void> updateFuelAllowanceTransaction(int transactionId, double newAmount, {bool applyToFuture = false}) async {
    await _db.transaction(() async {
      await (_db.update(_db.transactions)..where((t) => t.id.equals(transactionId))).write(TransactionsCompanion(price: Value(newAmount)));
      if (applyToFuture) {
        final history = await (_db.select(_db.fuelAllowanceHistory)..where((h) => h.transactionId.equals(transactionId))).getSingleOrNull();
        if (history != null) {
          await (_db.update(_db.fuelAllowances)..where((a) => a.id.equals(history.allowanceId)))
              .write(FuelAllowancesCompanion(amount: Value(newAmount)));
        }
      }
    });
    notifyListeners();
  }

  /// Au démarrage : génère les versements du jour (au plus une vérification par jour), puis rafraîchit l'UI.
  Future<void> checkFuelAllowanceRefresh() async {
    await checkForFuelAllowanceRefresh(_db);
    notifyListeners();
  }

  Future<bool> checkDateMileageCorrect(int carId, DateTime date, int kilometers, {int? exceptTransactionId}) async {
    bool error = false;
    final r = await (_db.select(_db.transactions)..where((t) =>
      t.carId.equals(carId) & t.kilometers.isNotNull() & (exceptTransactionId != null ? t.id.equals(exceptTransactionId).not() : Constant(true)) &
        (
          (t.date.isBiggerThan(Constant(date)) & t.kilometers.isSmallerThan(Constant(kilometers))) |
          (t.date.isSmallerThan(Constant(date)) & t.kilometers.isBiggerThan(Constant(kilometers)))
        )
    )..limit(1)).get();
    if (r.isNotEmpty) {
      error = true;
    }
    return error;
  }


  Future<void> deleteTransaction(int transactionId) async {
    final files = await attachments.forTransaction(transactionId);
    await _db.transaction(() async {
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(transactionId))).go();
    });
    await attachments.deleteStoredFiles(files);
    notifyListeners();
  }

  Future<void> updateTransactionPrice(int transactionId, double newPrice) async {
    final current = await (_db.select(_db.transactions)..where((t) => t.id.equals(transactionId))).getSingleOrNull();
    if (current != null) {
      await _db.update(_db.transactions).replace(current.copyWith(price: newPrice));
      notifyListeners();
    }
  }


  Future<int> addInsurance(int carId, InsuranceCompanion insurance, {AttachmentDraft? attachmentDraft}) async {
    final id = await _db.into(_db.insurance).insert(insurance);
    if (attachmentDraft != null) await attachments.commit(attachmentDraft, insuranceId: id);
    await refreshInsuranceTransaction(_db);
    notifyListeners();
    return id;
  }

  Future<void> updateInsurance(int insuranceId, InsuranceCompanion insurance, {AttachmentDraft? attachmentDraft}) async {
    await _db.update(_db.insurance).replace(insurance.copyWith(id: Value(insuranceId)));
    if (attachmentDraft != null) await attachments.commit(attachmentDraft, insuranceId: insuranceId);
    await refreshInsuranceTransaction(_db);
    notifyListeners();
  }

  Future<void> deleteInsurance(int insuranceId) async {
    final files = await attachments.forInsurance(insuranceId);
    // la FK insuranceHistory.insuranceId est en SET NULL : on supprime donc explicitement les transactions liées
    // (leurs lignes insuranceHistory partent en cascade avec elles)
    await _db.transaction(() async {
      final relatedHistory = await (_db.select(_db.insuranceHistory)
        ..where((h) => h.insuranceId.equals(insuranceId))).get();
      for (final history in relatedHistory) {
        await (_db.delete(_db.transactions)
          ..where((t) => t.id.equals(history.transactionId))).go();
      }
      await (_db.delete(_db.insurance)
        ..where((i) => i.id.equals(insuranceId))).go();
    });
    await attachments.deleteStoredFiles(files);
    await setInsuranceReminder(insuranceId, null);
    notifyListeners();
  }

  /// Vérifie (au plus tous les 3 jours) les prélèvements d'assurance manquants, puis rafraîchit l'UI.
  Future<void> checkInsuranceRefresh() async {
    await checkForInsuranceRefresh(_db);
    notifyListeners();
  }

  String _insuranceReminderKey(int insuranceId) => 'insuranceReminder_$insuranceId';

  Future<DateTime?> getInsuranceReminder(int insuranceId) async {
    final row = await (_db.select(_db.metadatas)..where((m) => m.key.equals(_insuranceReminderKey(insuranceId)))).getSingleOrNull();
    return row?.dateValue1;
  }

  /// Enregistre (ou supprime si [date] est null) la date de rappel d'échéance d'une assurance.
  Future<void> setInsuranceReminder(int insuranceId, DateTime? date) async {
    final key = _insuranceReminderKey(insuranceId);
    if (date == null) {
      await (_db.delete(_db.metadatas)..where((m) => m.key.equals(key))).go();
    } else {
      await _db.into(_db.metadatas).insertOnConflictUpdate(MetadatasCompanion(key: Value(key), dateValue1: Value(date)));
    }
  }


  Future<void> exportData() async {
    await exportService.exportData();
  }

  /// Renvoie le résumé de l'import, ou null si l'utilisateur a annulé le choix du fichier.
  Future<ImportResult?> importData() async {
    final result = await exportService.importData();
    await _loadData(); // Reload data after import
    return result;
  }

  /// Restauration depuis un fichier : remplace toutes les données actuelles (contrairement à [importData] qui s'y ajoute).
  /// Renvoie null si l'utilisateur annule le choix du fichier.
  Future<ImportResult?> restoreFromFile() async {
    final result = await exportService.importData(replaceExisting: true);
    if (result != null) await _afterRestore(result);
    return result;
  }

  /// Restauration d'une sauvegarde de la destination (Drive ou dossier) : remplace toutes les données actuelles.
  Future<ImportResult> restoreFromBackup(BackupEntry entry) async {
    final bytes = await backup.download(entry);
    final result = await exportService.importFromBytes(bytes, replaceExisting: true);
    await _afterRestore(result);
    return result;
  }

  Future<void> _afterRestore(ImportResult result) async {
    // les rappels programmés des anciennes assurances n'ont plus de sens
    for (final id in result.replacedInsuranceIds) {
      try {
        await cancelInsuranceReminder(id);
      } catch (_) {}
    }
    await attachments.cleanupOrphans();
    await _loadData();
  }
}