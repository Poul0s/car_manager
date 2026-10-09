import 'package:car_manager/pages/Statistics/CarpoolStats.dart';

/// Point d'une courbe (axe X = date, axe Y = valeur)
class ChartPoint {
  DateTime date;
  double value;
  ChartPoint(this.date, this.value);
}

/// Résumé financier sur une période
class FinancialSummary {
  double totalExpenses;
  double totalGains;
  double balance;
  double monthlyAvgExpenses; // moyenne mensuelle sur la période
  double monthlyAvgGains;
  List<ChartPoint> expenseCurve;
  List<ChartPoint> gainCurve;
  List<ChartPoint> balanceCurve;
  Map<String, double> expenseByCategory;
  Map<String, double> gainByCategory;

  FinancialSummary({
    this.totalExpenses = 0,
    this.totalGains = 0,
    this.balance = 0,
    this.monthlyAvgExpenses = 0,
    this.monthlyAvgGains = 0,
    required this.expenseCurve,
    required this.gainCurve,
    required this.balanceCurve,
    required this.expenseByCategory,
    required this.gainByCategory,
  });
}

/// Résumé consommation carburant
class FuelSummary {
  double avgConsumptionTotal;    // L/100km sur toute la période
  double? trend;                 // % évolution (négatif = amélioration) ; null = pas calculable (moins de 2 mois avec données)
  List<ChartPoint> consumptionCurve;

  FuelSummary({
    this.avgConsumptionTotal = 0,
    this.trend,
    required this.consumptionCurve,
  });
}

/// Résumé kilométrage
class DistanceSummary {
  double totalKm;
  double monthlyAvgKm;
  double? trend;               // % évolution ; null = pas calculable (moins de 2 mois avec données)
  List<ChartPoint> kmCurve;
  // List<ChartPoint> kmByMonth; // pour l'histogramme

  DistanceSummary({
    this.totalKm = 0,
    this.monthlyAvgKm = 0,
    this.trend,
    this.kmCurve = const [],
    // this.kmByMonth = const [],
  });
}

class StatsSummary {
  final FinancialSummary financial;
  final FuelSummary fuel;
  final DistanceSummary distance;
  final CarpoolSummary carpool;

  const StatsSummary({
    required this.financial,
    required this.fuel,
    required this.distance,
    this.carpool = CarpoolSummary.empty,
  });
}
