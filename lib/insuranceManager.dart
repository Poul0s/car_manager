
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
    DateTime limit = DateTime.now();
    if (insurance.lastPayment != null && insurance.lastPayment!.isBefore(limit)) {
      limit = insurance.lastPayment!;
    }

    while (currTransaction.isBefore(limit)) {
      while (transactionIdx < transactions.length && transactions[transactionIdx].transaction.date.difference(currTransaction).inDays < -3) {
        transactionIdx++;
      }


      if (transactionIdx >= transactions.length || transactions[transactionIdx].transaction.date.difference(currTransaction).inDays > 3) {
        db.transaction(() async {
          final newTransactionDetails = TransactionsCompanion(
            carId: Value(insurance.carId),
            date: Value(currTransaction),
            kilometers: Value(null),
            price: Value(insurance.price),
            category: Value("insurance"),
          );

          db.into(db.transactions).insert(newTransactionDetails).then((newTransactionId) {

            final newInsuranceHistory = InsuranceHistoryCompanion(
              insuranceId: Value(insurance.id),
              transactionId: Value(newTransactionId)
            );
            db.into(db.insuranceHistory).insert(newInsuranceHistory);
          });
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

    db.into(db.metadatas).insertOnConflictUpdate(checkCompanion);
  }
}
