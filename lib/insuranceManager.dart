
import 'package:car_manager/database.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';



Future<void> refreshInsuranceTransaction(AppDatabase db) async {
  final activeInsurances = await (db.select(db.insurance)..where((tbl) => tbl.active.equals(true))).get();

  for (final insurance in activeInsurances) {
    final rawTransactions = await (db.select(db.insuranceHistory).join([
      innerJoin(db.transactions, db.insuranceHistory.transactionId.equalsExp(db.transactions.id))
    ])..where(db.insuranceHistory.insuranceId.equals(insurance.id))..orderBy([OrderingTerm.asc(db.transactions.date)])).get();
    
    final transactions = rawTransactions.map((row) {
      final transactionData = row.readTable(db.transactions);
      final insuranceHistoryData = row.readTable(db.insuranceHistory);
      return InsuranceTransaction(transactionData, insuranceHistoryData);
    }).toList();

    int transactionIdx = 0;
    DateTime currTransaction = insurance.firstPayment;
    int initialDayOfPayment = insurance.firstPayment.day;
    // comparaison au jour près : le prélèvement du jour de fin de contrat est inclus
    DateTime limit = DateUtils.dateOnly(DateTime.now());
    if (insurance.lastPayment != null && DateUtils.dateOnly(insurance.lastPayment!).isBefore(limit)) {
      limit = DateUtils.dateOnly(insurance.lastPayment!);
    }

    while (!DateUtils.dateOnly(currTransaction).isAfter(limit)) {
      while (transactionIdx < transactions.length && transactions[transactionIdx].transaction.date.difference(currTransaction).inDays < -3) {
        transactionIdx++;
      }


      if (transactionIdx >= transactions.length || transactions[transactionIdx].transaction.date.difference(currTransaction).inDays > 3) {
        // Calcul du prix : mensuel + surcoût de renouvellement au mois anniversaire
        final bool isAnniversaryMonth = currTransaction.month == insurance.firstPayment.month &&
            currTransaction.year > insurance.firstPayment.year;
        final double transactionPrice = insurance.price +
            (isAnniversaryMonth && insurance.renewalPrice != null ? insurance.renewalPrice! : 0);

        await db.transaction(() async {
          final newTransactionDetails = TransactionsCompanion(
            carId: Value(insurance.carId),
            date: Value(currTransaction),
            kilometers: Value(null),
            price: Value(transactionPrice),
            category: Value("insurance"),
          );

          final newTransactionId = await db.into(db.transactions).insert(newTransactionDetails);

          final newInsuranceHistory = InsuranceHistoryCompanion(
            insuranceId: Value(insurance.id),
            transactionId: Value(newTransactionId),
          );
          await db.into(db.insuranceHistory).insert(newInsuranceHistory);
        });
      }

      DateTime lastDayNextMonth = DateTime(currTransaction.year, currTransaction.month + 2, 0);
      if (lastDayNextMonth.day < initialDayOfPayment) {
        currTransaction = DateTime(currTransaction.year, currTransaction.month + 1, lastDayNextMonth.day);
      } else {
        currTransaction = DateTime(currTransaction.year, currTransaction.month + 1, initialDayOfPayment);
      }
    }
  }
}

Future<void> checkForInsuranceRefresh(AppDatabase db) async {
  final lastCheck = await (db.select(db.metadatas)..where((tbl) => tbl.key.equals("insuranceLastCheck"))).getSingleOrNull();

  if (lastCheck == null || lastCheck.dateValue1 == null || DateTime.now().difference(lastCheck.dateValue1!).inDays > 3) {

    await refreshInsuranceTransaction(db);

    final checkCompanion = MetadatasCompanion(
      key: Value("insuranceLastCheck"),
      dateValue1: Value(DateUtils.dateOnly(DateTime.now()))
    );

    await db.into(db.metadatas).insertOnConflictUpdate(checkCompanion);
  }
}
