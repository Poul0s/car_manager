
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/pages/Statistics/StatsModel.dart';
import 'package:flutter_test/flutter_test.dart';

int _id = 0;

FuelTransaction fill(DateTime date, {required int km, required double liters, bool full = true}) => FuelTransaction(
      Transaction(id: ++_id, carId: 1, date: date, price: liters * 1.8, category: 'fuel', kilometers: km),
      FuelHistoryData(transactionId: _id, fuelAmount: liters, tankFull: full, generated: false),
    );

TransactionWithDetails odometerEntry(DateTime date, int km) =>
    RawTransaction(Transaction(id: ++_id, carId: 1, date: date, price: 10, category: 'maintenance', kilometers: km));

List<ChartPoint> curve(List<double> values) => [for (int i = 0; i < values.length; i++) ChartPoint(DateTime(2026, 1 + i), values[i])];

void main() {
  group('curveTrend', () {
    test('évolution entre le premier et le dernier mois AVEC données', () {
      expect(curveTrend(curve([8, 9, 10])), closeTo(25, 1e-9));
      expect(curveTrend(curve([10, 6])), closeTo(-40, 1e-9));
      expect(curveTrend(curve([5.5, 5.5])), 0);
    });

    test('les mois sans donnée (0) sont ignorés, où qu\'ils soient', () {
      expect(curveTrend(curve([0, 8, 6, 0])), closeTo(-25, 1e-9)); // vides aux deux extrémités : avant « NaN »
      expect(curveTrend(curve([5.5, 6, 0])), closeTo(((6 - 5.5) / 5.5) * 100, 1e-9)); // dernier mois vide : avant « -100 % »
      expect(curveTrend(curve([0, 0, 7, 0, 9])), closeTo(((9 - 7) / 7) * 100, 1e-9));
      expect(curveTrend(curve([8, 0, 0, 0, 4])), closeTo(-50, 1e-9)); // trou au milieu
    });

    test('pas calculable (null) : moins de deux mois avec données', () {
      expect(curveTrend(curve([])), isNull);
      expect(curveTrend(curve([0, 0, 0])), isNull);
      expect(curveTrend(curve([0, 5.5, 0])), isNull); // un seul mois : « 5,5 L puis rien » n'est pas une évolution
    });

    test('jamais NaN ni infini, même avec des valeurs aberrantes', () {
      final weird = curve([double.nan, 8, double.infinity, 6, double.nan]);
      final trend = curveTrend(weird);
      expect(trend, isNotNull);
      expect(trend!.isFinite, true);
      expect(trend, closeTo(-25, 1e-9));
      expect(curveTrend(curve([double.nan, double.infinity, -3])), isNull);
    });
  });

  group('consommation de carburant', () {
    final from = DateTime(2026, 2, 1);
    final to = DateTime(2026, 6, 30);

    test('dernier mois sans plein : plus de « 100 % » ; les mois vides ne comptent pas', () {
      // segment 10 fév -> 10 mars : 40 L pour 500 km = 8 L/100 en février et en mars ; avril à juin sans consommation
      final summary = calculateFuelSummarySync([
        fill(DateTime(2026, 2, 10), km: 1000, liters: 30),
        fill(DateTime(2026, 3, 10), km: 1500, liters: 40),
      ], from, to);
      expect(summary.consumptionCurve.map((p) => p.value.round()), [8, 8, 0, 0, 0]);
      expect(summary.trend, 0); // avant : -100 % (de 8 L à 0 L)
      expect(summary.avgConsumptionTotal, closeTo(8, 0.01)); // la moyenne ignorait déjà les mois vides
    });

    test('premier ET dernier mois vides : plus de « NaN »', () {
      final summary = calculateFuelSummarySync([
        fill(DateTime(2026, 2, 10), km: 1000, liters: 30),
        fill(DateTime(2026, 3, 10), km: 1500, liters: 40),
        fill(DateTime(2026, 4, 10), km: 2300, liters: 40),
      ], DateTime(2026, 1, 1), to);
      expect(summary.consumptionCurve.first.value, 0); // janvier : rien consommé
      expect(summary.consumptionCurve.last.value, 0); // juin : rien consommé
      expect(summary.trend, isNotNull);
      expect(summary.trend!.isFinite, true);
      // février 8 L/100 -> avril 5 L/100
      expect(summary.trend, closeTo(-37.5, 0.01));
    });

    test('un seul mois avec données, ou aucune donnée : pas de tendance (rien à comparer)', () {
      final oneMonth = calculateFuelSummarySync([
        fill(DateTime(2026, 3, 1), km: 1000, liters: 30),
        fill(DateTime(2026, 3, 20), km: 1300, liters: 24),
      ], DateTime(2026, 1, 1), to);
      expect(oneMonth.consumptionCurve.where((p) => p.value > 0), hasLength(1));
      expect(oneMonth.trend, isNull);
      expect(oneMonth.avgConsumptionTotal, closeTo(8, 0.01));

      final nothing = calculateFuelSummarySync(<FuelTransaction>[], from, to);
      expect(nothing.trend, isNull);
      expect(nothing.avgConsumptionTotal, 0);
    });

    test('pleins sans kilométrage ou partiels : aucune valeur invalide', () {
      final summary = calculateFuelSummarySync([
        fill(DateTime(2026, 2, 10), km: 1000, liters: 30, full: false),
        fill(DateTime(2026, 3, 10), km: 1000, liters: 30, full: false),
      ], from, to);
      expect(summary.consumptionCurve.every((p) => p.value.isFinite), true);
      expect(summary.trend, isNull);
    });
  });

  group('kilométrage et finances', () {
    test('kilométrage : mois vides aux extrémités, jamais NaN ni infini', () {
      final summary = calculateDistanceSummarySync([
        odometerEntry(DateTime(2026, 2, 15), 1000),
        odometerEntry(DateTime(2026, 3, 15), 1500),
        odometerEntry(DateTime(2026, 4, 15), 2300),
      ], DateTime(2026, 1, 1), DateTime(2026, 6, 30));
      expect(summary.kmCurve.first.value, 0);
      expect(summary.kmCurve.last.value, 0);
      expect(summary.trend, isNotNull);
      expect(summary.trend!.isFinite, true);
      expect(summary.totalKm, closeTo(1300, 1));
      expect(summary.monthlyAvgKm.isFinite, true);
    });

    test('kilométrage : sans donnée, pas de tendance', () {
      final summary = calculateDistanceSummarySync(<TransactionWithDetails>[], DateTime(2026, 1, 1), DateTime(2026, 6, 30));
      expect(summary.trend, isNull);
      expect(summary.totalKm, 0);
    });

    test('finances : période de moins de 15 jours, moyennes mensuelles finies (avant : NaN / infini)', () {
      final day = DateTime(2026, 3, 10);
      final expense = RawTransaction(Transaction(id: ++_id, carId: 1, date: day, price: 60, category: 'fuel', kilometers: null));
      final fuelTx = fill(day, km: 1000, liters: 30);
      final summary = calculateFinancialSummarySync([fuelTx, expense], day, day);
      expect(summary.monthlyAvgExpenses.isFinite, true);
      expect(summary.monthlyAvgGains.isFinite, true);

      final empty = calculateFinancialSummarySync(<TransactionWithDetails>[], day, day);
      expect(empty.monthlyAvgExpenses, 0); // avant : 0/0 = NaN
      expect(empty.monthlyAvgGains, 0);
    });
  });
}
