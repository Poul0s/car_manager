import 'dart:math';

import 'package:car_manager/pages/Statistics/CarpoolStats.dart';
import 'package:car_manager/pages/Statistics/StatsModel.dart';
import 'package:car_manager/database.dart';
import 'package:flutter/foundation.dart';

class _transacParam {
  List<TransactionWithDetails> transactions;
  DateTime from;
  DateTime to;
  _transacParam(this.transactions, this.from, this.to);
}

List<ChartPoint> generateCurve(DateTime from, DateTime to, bool CurveInYear) {
  List<ChartPoint> points = [];
  if (CurveInYear) {
    for (int year = from.year; year <= to.year; year++) {
      points.add(ChartPoint(DateTime(year), 0));
    }
  } else {
    int year = from.year;
    int month = from.month;
    while (year < to.year || (year == to.year && month <= to.month)) {
      points.add(ChartPoint(DateTime(year, month), 0));
      month++;
      if (month > 12) {
        month = 1;
        year++;
      }
    }
  }
  return points;
}

/// Évolution (en %) entre le premier et le dernier mois qui ont une valeur dans une courbe mensuelle.
/// Un mois sans donnée (valeur nulle : pas de plein terminé, pas de relevé de compteur…) n'est pas un mois « à zéro » :
/// il est ignoré, sinon on obtiendrait « -100 % » (dernier mois vide) ou « NaN » / « infini » (premier mois vide).
/// Renvoie null s'il y a moins de deux mois avec données : l'évolution n'est alors pas calculable.
double? curveTrend(List<ChartPoint> curve) {
  final valid = curve.where((p) => p.value.isFinite && p.value > 0).toList();
  if (valid.length < 2) return null;
  return (valid.last.value - valid.first.value) / valid.first.value * 100;
}

// todo set as compute
FinancialSummary _calculateFinancialSummary(_transacParam args) {
  final List<TransactionWithDetails> transactions = args.transactions;
  final DateTime from = args.from;
  final DateTime to = args.to;

  final bool curveInYear = (to.year > from.year + 1) || (to.year > from.year && to.month > from.month);
  final months = (to.difference(from).inDays / 30.4375).round();
  
  FinancialSummary financialSummary = FinancialSummary(
    expenseCurve: generateCurve(from, to, curveInYear),
    gainCurve: generateCurve(from, to, curveInYear),
    balanceCurve: generateCurve(from, to, curveInYear),
    expenseByCategory: {},
    gainByCategory: {}
  );


  final curveIdxPad = curveInYear ? from.year : from.year * 12 + from.month;



  for (var tx in transactions) {
    // financial

    // Les pleins pris juste avant / après la période (nécessaires au calcul de la consommation) ne sont pas des dépenses de la
    // période, même s'ils tombent dans le même mois que son début ou sa fin.
    if (tx.transaction.date.isBefore(from) || tx.transaction.date.isAfter(to)) continue;

    final curveIdx = (curveInYear ? tx.transaction.date.year : tx.transaction.date.year * 12 + tx.transaction.date.month) - curveIdxPad;
    if (curveIdx < 0 || curveIdx >= financialSummary.expenseCurve.length) continue;
    if (tx is FuelTransaction || tx is MaintenanceTransaction || tx is InsuranceTransaction || tx is RepairTransaction || tx.transaction.category == 'insurance' || tx.transaction.category == 'repair') {
      financialSummary.totalExpenses += tx.transaction.price;
      financialSummary.expenseCurve[curveIdx].value += tx.transaction.price;
      financialSummary.expenseByCategory[tx.transaction.category] = (financialSummary.expenseByCategory[tx.transaction.category] ?? 0) + tx.transaction.price;
    } else {
      financialSummary.totalGains += tx.transaction.price;
      financialSummary.gainCurve[curveIdx].value += tx.transaction.price;
      financialSummary.gainByCategory[tx.transaction.category] = (financialSummary.gainByCategory[tx.transaction.category] ?? 0) + tx.transaction.price;
    }
  }

  for (int i = 0; i < financialSummary.balanceCurve.length; i++) {
    financialSummary.balanceCurve[i].value = financialSummary.gainCurve[i].value - financialSummary.expenseCurve[i].value;
  }
 
  // financial
  // période de moins de 15 jours : `months` vaut 0 ; on divise par 1 (sinon « NaN » ou « infini » à l'écran)
  final divisor = max(1, months);
  financialSummary.monthlyAvgExpenses = financialSummary.totalExpenses / divisor;
  financialSummary.monthlyAvgGains = financialSummary.totalGains / divisor;
  financialSummary.balance = financialSummary.totalGains - financialSummary.totalExpenses;

  return financialSummary;
}

FuelSummary _calculateFuelSummary(_transacParam args) { // todo include la last fuel transaction before "from" with fullTank + tt les fuelTransaction entre; maybe for to also

  final List<FuelTransaction> transactions = args.transactions as List<FuelTransaction>;
  final DateTime from = args.from;
  final DateTime to = args.to;

  final bool curveInYear = (to.year > from.year + 1) || (to.year > from.year && to.month > from.month);
  FuelSummary fuelSummary = FuelSummary(consumptionCurve: generateCurve(from, to, curveInYear));
  List<double> nbKmByMonth = List.filled(fuelSummary.consumptionCurve.length, 0.0);
  final curveIdxPad = curveInYear ? from.year : from.year * 12 + from.month;

  List<FuelTransaction> transactionLastFullTank = [];

  for (var tx in transactions) {
    if ((transactionLastFullTank.isEmpty && tx.fuel.tankFull && tx.transaction.kilometers != null)
        || (transactionLastFullTank.isNotEmpty && (!tx.fuel.tankFull || tx.transaction.kilometers == null))) {
      transactionLastFullTank.add(tx);
    } else if (transactionLastFullTank.isNotEmpty && tx.fuel.tankFull && tx.transaction.kilometers != null) {
      transactionLastFullTank.add(tx);
      final totalFuel = transactionLastFullTank.skip(1).fold(0.0, (sum, tx) => sum + tx.fuel.fuelAmount);
      final totalKm = transactionLastFullTank.last.transaction.kilometers! - transactionLastFullTank.first.transaction.kilometers!;
      
      // final consumption = totalFuel / totalKm * 100;
      final curveStartIdx = (curveInYear ? transactionLastFullTank.first.transaction.date.year : transactionLastFullTank.first.transaction.date.year * 12 + transactionLastFullTank.first.transaction.date.month) - curveIdxPad;
      final curveEndIdx = (curveInYear ? transactionLastFullTank.last.transaction.date.year : transactionLastFullTank.last.transaction.date.year * 12 + transactionLastFullTank.last.transaction.date.month) - curveIdxPad;
      // final curveStartIdx = curveEndIdx;

      final ratio = curveEndIdx - curveStartIdx + 1;
      for (int i = max(0, curveStartIdx); i <= min(curveEndIdx, fuelSummary.consumptionCurve.length - 1); i++) {
        fuelSummary.consumptionCurve[i].value += totalFuel / ratio;
        nbKmByMonth[i] += totalKm / ratio;
      }
      transactionLastFullTank.clear();
      transactionLastFullTank.add(tx);
    }
  }

  for (int i = 0; i < fuelSummary.consumptionCurve.length; i++) {
    if (nbKmByMonth[i] > 0) {
      fuelSummary.consumptionCurve[i].value = fuelSummary.consumptionCurve[i].value / nbKmByMonth[i] * 100;
    }
  }

  
  int validPoints = fuelSummary.consumptionCurve.where((point) => point.value > 0).length;
  if (validPoints > 0) {
    fuelSummary.avgConsumptionTotal = fuelSummary.consumptionCurve.fold(0.0, (sum, point) => sum + point.value) / validPoints;
  } else {
    fuelSummary.avgConsumptionTotal = 0.0;
  }

  fuelSummary.trend = curveTrend(fuelSummary.consumptionCurve);

  return fuelSummary;
}

DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

/// Kilométrage de la période. Entre deux relevés de compteur consécutifs, les kilomètres sont répartis au prorata du temps
/// sur chaque mois (ou année) traversé, et seule la partie comprise entre [from] et [to] est comptée : le total correspond donc
/// exactement aux dates choisies, y compris pour une plage qui commence ou finit en milieu de mois.
DistanceSummary _calculateDistanceSummary(_transacParam args) {
  final List<TransactionWithDetails> transactions = args.transactions;
  final DateTime from = args.from;
  final DateTime to = args.to;

  final bool curveInYear = (to.year > from.year + 1) || (to.year > from.year && to.month > from.month);
  DistanceSummary distanceSummary = DistanceSummary(
    kmCurve: generateCurve(from, to, curveInYear));

  // relevés de compteur, du plus ancien au plus récent (à date égale, le plus petit kilométrage d'abord)
  final readings = transactions.where((tx) => tx.transaction.kilometers != null).map((tx) => tx.transaction).toList()
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.kilometers!.compareTo(b.kilometers!);
    });

  for (int i = 1; i < readings.length; i++) {
    final previous = readings[i - 1];
    final current = readings[i];
    final km = current.kilometers! - previous.kilometers!;
    if (km <= 0) continue; // compteur incohérent (retour en arrière) : ignoré
    final span = current.date.difference(previous.date).inMicroseconds;

    for (final point in distanceSummary.kmCurve) {
      final bucketStart = point.date;
      final bucketEnd = curveInYear ? DateTime(bucketStart.year + 1) : DateTime(bucketStart.year, bucketStart.month + 1);

      if (span <= 0) {
        // deux relevés au même instant : les kilomètres sont rattachés à cet instant
        final at = previous.date;
        if (!at.isBefore(_later(bucketStart, from)) && at.isBefore(bucketEnd) && !at.isAfter(to)) point.value += km;
        continue;
      }
      final overlap = _earlier(_earlier(current.date, bucketEnd), to).difference(_later(_later(previous.date, bucketStart), from)).inMicroseconds;
      if (overlap > 0) point.value += km * overlap / span;
    }
  }

  distanceSummary.totalKm = distanceSummary.kmCurve.fold(0.0, (sum, point) => sum + point.value);
  distanceSummary.monthlyAvgKm = distanceSummary.totalKm / max(1, distanceSummary.kmCurve.fold(0, (sum, point) => sum + (point.value != 0 ? 1 : 0)));

  distanceSummary.trend = curveTrend(distanceSummary.kmCurve);

  return distanceSummary;
}

/// Calculs synchrones (sans isolate), pour les tests.
@visibleForTesting
FuelSummary calculateFuelSummarySync(List<FuelTransaction> transactions, DateTime from, DateTime to) =>
    _calculateFuelSummary(_transacParam(transactions, from, to));

@visibleForTesting
DistanceSummary calculateDistanceSummarySync(List<TransactionWithDetails> transactions, DateTime from, DateTime to) =>
    _calculateDistanceSummary(_transacParam(transactions, from, to));

/// Calcul financier synchrone (sans isolate), pour les tests.
@visibleForTesting
FinancialSummary calculateFinancialSummarySync(List<TransactionWithDetails> transactions, DateTime from, DateTime to) =>
    _calculateFinancialSummary(_transacParam(transactions, from, to));

CarpoolSummary _calculateCarpoolSummary(_transacParam args) => calculateCarpoolSummary(args.transactions);

Future<StatsSummary> calculateStatsSummary(List<TransactionWithDetails> transactions, DateTime from, DateTime to) async {
  var results = await Future.wait([
    compute(_calculateFinancialSummary, _transacParam(transactions, from, to)),
    compute(_calculateFuelSummary, _transacParam(transactions.whereType<FuelTransaction>().toList(), from, to)),
    compute(_calculateDistanceSummary, _transacParam(transactions, from, to)),
    compute(_calculateCarpoolSummary, _transacParam(transactions, from, to))
  ]);

  return StatsSummary(
    financial: results[0] as FinancialSummary,
    fuel: results[1] as FuelSummary,
    distance: results[2] as DistanceSummary,
    carpool: results[3] as CarpoolSummary
  );
}