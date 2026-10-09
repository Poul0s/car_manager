import 'package:car_manager/database.dart';
import 'package:car_manager/monthlySchedule.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

/// Catégorie des transactions de prime essence.
const String fuelAllowanceCategory = 'fuel_allowance';

/// Écart toléré entre la date prévue d'un versement et celle d'une transaction existante pour la considérer
/// comme ce versement (évite de régénérer un versement dont la date a été déplacée).
const int _matchToleranceDays = 3;

/// Génère les versements manquants de toutes les primes : un par mois, du premier versement jusqu'à aujourd'hui
/// (ou jusqu'au dernier versement si la prime est terminée). Un versement déjà présent, même modifié à la main,
/// n'est jamais touché ni dupliqué ; le montant des nouveaux est le montant mensuel actuel de la prime.
Future<void> refreshFuelAllowanceTransactions(AppDatabase db, {DateTime? now}) async {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final allowances = await db.select(db.fuelAllowances).get();

  for (final allowance in allowances) {
    final existingRows = await (db.select(db.fuelAllowanceHistory).join([
      innerJoin(db.transactions, db.fuelAllowanceHistory.transactionId.equalsExp(db.transactions.id))
    ])..where(db.fuelAllowanceHistory.allowanceId.equals(allowance.id))..orderBy([OrderingTerm.asc(db.transactions.date)])).get();
    final existingDates = existingRows.map((row) => row.readTable(db.transactions).date).toList();

    var limit = today;
    if (allowance.lastPayment != null && DateUtils.dateOnly(allowance.lastPayment!).isBefore(limit)) {
      limit = DateUtils.dateOnly(allowance.lastPayment!);
    }

    var due = allowance.firstPayment;
    final initialDay = allowance.firstPayment.day;
    var idx = 0;

    while (!DateUtils.dateOnly(due).isAfter(limit)) {
      // on saute les versements existants antérieurs à celui-ci
      while (idx < existingDates.length && existingDates[idx].difference(due).inDays < -_matchToleranceDays) {
        idx++;
      }
      final alreadyThere = idx < existingDates.length && existingDates[idx].difference(due).inDays <= _matchToleranceDays;

      if (!alreadyThere) {
        final dueDate = due;
        await db.transaction(() async {
          final transactionId = await db.into(db.transactions).insert(TransactionsCompanion(
            carId: Value(allowance.carId),
            date: Value(dueDate),
            kilometers: const Value(null),
            price: Value(allowance.amount),
            category: const Value(fuelAllowanceCategory),
          ));
          await db.into(db.fuelAllowanceHistory).insert(FuelAllowanceHistoryCompanion(
            transactionId: Value(transactionId),
            allowanceId: Value(allowance.id),
            expectedAmount: Value(allowance.amount),
          ));
        });
      }

      due = nextMonthlyDate(due, initialDay);
    }
  }
}

/// Vérifie une fois par jour (au plus) s'il manque des versements, au démarrage de l'application.
Future<void> checkForFuelAllowanceRefresh(AppDatabase db, {DateTime? now}) async {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final lastCheck = await (db.select(db.metadatas)..where((tbl) => tbl.key.equals('fuelAllowanceLastCheck'))).getSingleOrNull();

  if (lastCheck?.dateValue1 == null || DateUtils.dateOnly(lastCheck!.dateValue1!).isBefore(today)) {
    await refreshFuelAllowanceTransactions(db, now: now);
    await db.into(db.metadatas).insertOnConflictUpdate(MetadatasCompanion(
      key: const Value('fuelAllowanceLastCheck'),
      dateValue1: Value(today),
    ));
  }
}

enum FuelAllowanceStatus { upcoming, active, ended }

/// État d'une prime à la date [now] : pas encore commencée, en cours, ou terminée (dernier versement passé).
FuelAllowanceStatus fuelAllowanceStatus(FuelAllowance allowance, DateTime now) {
  final today = DateUtils.dateOnly(now);
  if (DateUtils.dateOnly(allowance.firstPayment).isAfter(today)) return FuelAllowanceStatus.upcoming;
  final end = allowance.lastPayment;
  if (end != null && DateUtils.dateOnly(end).isBefore(today)) return FuelAllowanceStatus.ended;
  return FuelAllowanceStatus.active;
}
