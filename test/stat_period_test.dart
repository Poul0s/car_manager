
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/pages/Statistics/StatPeriod.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _id = 0;

TransactionWithDetails reading(DateTime date, int km) =>
    RawTransaction(Transaction(id: ++_id, carId: 1, date: date, price: 0, category: 'other', kilometers: km));

FuelTransaction fill(DateTime date, {required int km, required double liters, double? price}) => FuelTransaction(
      Transaction(id: ++_id, carId: 1, date: date, price: price ?? liters * 1.8, category: 'fuel', kilometers: km),
      FuelHistoryData(transactionId: _id, fuelAmount: liters, tankFull: true, generated: false),
    );

TransactionWithDetails maintenance(DateTime date, double price) =>
    MaintenanceTransaction(Transaction(id: ++_id, carId: 1, date: date, price: price, category: 'maintenance', kilometers: null),
        Maintenance(transactionId: _id, type: 'x', nextReminderDate: null, nextReminderMileage: null));

DateTimeRange range(DateTime start, DateTime end) => DateTimeRange(start: start, end: end);

void main() {
  group('bornes de la période', () {
    final now = DateTime(2026, 10, 9, 15, 30);

    test('périodes fixes : les N derniers jours jusqu\'à maintenant', () {
      final b = statPeriodBounds(StatPeriod.threeMonths, now: now);
      expect(b.to, now);
      expect(b.from, now.subtract(const Duration(days: 90)));
      expect(statPeriodBounds(StatPeriod.oneYear, now: now).from, now.subtract(const Duration(days: 365)));
    });

    test('personnalisée : du début du premier jour à la FIN du dernier jour choisi, heures ignorées', () {
      final b = statPeriodBounds(StatPeriod.custom, now: now, custom: range(DateTime(2026, 3, 5, 18, 45), DateTime(2026, 3, 20, 3, 10)));
      expect(b.from, DateTime(2026, 3, 5));
      expect(b.to, DateTime(2026, 3, 20, 23, 59, 59, 999)); // une transaction du 20 mars à 23 h est comprise
    });

    test('personnalisée sans plage choisie : on retombe sur 6 mois ; un seul jour est une plage valide', () {
      final fallback = statPeriodBounds(StatPeriod.custom, now: now);
      expect(fallback.from, now.subtract(const Duration(days: 180)));
      expect(fallback.to, now);

      final oneDay = statPeriodBounds(StatPeriod.custom, now: now, custom: range(DateTime(2026, 3, 5), DateTime(2026, 3, 5)));
      expect(oneDay.from.isBefore(oneDay.to), true);
      expect(oneDay.to.difference(oneDay.from).inHours, 23);
    });

    test('la puce « Personnalisée » existe et n\'est pas « Tout »', () {
      expect(StatPeriod.values.last, StatPeriod.custom);
      expect(StatPeriod.custom.days, isNull);
      expect(StatPeriod.custom, isNot(StatPeriod.all));
    });
  });

  group('kilométrage exact sur la plage choisie', () {
    // relevés : 1er janv. 1000 km, 1er mars 1600 km (600 km sur 59 jours), 1er juin 2800 km (1200 km sur 92 jours)
    final readings = [
      reading(DateTime(2026, 1, 1), 1000),
      reading(DateTime(2026, 3, 1), 1600),
      reading(DateTime(2026, 6, 1), 2800),
    ];

    DateTime endOf(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

    test('toute la période : le total est exactement la différence du compteur (avant, des kilomètres se perdaient entre deux mois éloignés)', () {
      final summary = calculateDistanceSummarySync(readings, DateTime(2026, 1, 1), endOf(DateTime(2026, 6, 30)));
      expect(summary.totalKm, closeTo(1800, 0.01));
      // les mois traversés par un long intervalle reçoivent leur part (avant : 0 pour les mois intermédiaires)
      expect(summary.kmCurve.map((p) => p.value > 0), [true, true, true, true, true, false]); // janv. à mai ; juin : après le dernier relevé
    });

    test('plage coupée en plein mois : seuls les kilomètres de ces jours sont comptés', () {
      // du 1er fév. au 30 avril inclus : 28 jours du tronçon 1 (28/59 de 600 km) + 61 jours du tronçon 2 (mars 31 + avril 30 : 61/92 de 1200 km)
      final summary = calculateDistanceSummarySync(readings, DateTime(2026, 2, 1), endOf(DateTime(2026, 4, 30)));
      expect(summary.totalKm, closeTo(600 * 28 / 59 + 1200 * 61 / 92, 2)); // ±2 km : passage à l'heure d'été
      expect(summary.kmCurve, hasLength(3)); // février, mars, avril
      expect(summary.kmCurve[0].value, closeTo(600 * 28 / 59, 1)); // février : tout le tronçon 1 de cette période
      expect(summary.kmCurve[1].value, closeTo(1200 * 31 / 92, 1)); // mars : 31 jours du tronçon 2
    });

    test('plage dans un seul tronçon : proportion au jour près, jamais plus que le tronçon', () {
      // 10 -> 19 mars : 10 jours de l'intervalle 2 (92 jours, 1200 km)
      final summary = calculateDistanceSummarySync(readings, DateTime(2026, 3, 10), endOf(DateTime(2026, 3, 19)));
      expect(summary.totalKm, closeTo(1200 * 10 / 92, 1));
    });

    test('plage entièrement avant le premier relevé ou après le dernier : 0 km', () {
      expect(calculateDistanceSummarySync(readings, DateTime(2025, 6, 1), endOf(DateTime(2025, 8, 31))).totalKm, 0);
      expect(calculateDistanceSummarySync(readings, DateTime(2026, 7, 1), endOf(DateTime(2026, 8, 31))).totalKm, 0);
    });

    test('plus d\'un an : regroupement par année, même total', () {
      final long = [reading(DateTime(2025, 1, 1), 0), reading(DateTime(2026, 7, 1), 18000)];
      final summary = calculateDistanceSummarySync(long, DateTime(2025, 1, 1), endOf(DateTime(2026, 7, 1)));
      expect(summary.kmCurve, hasLength(2)); // 2025, 2026
      expect(summary.totalKm, closeTo(18000, 0.01));
      expect(summary.kmCurve[0].value, closeTo(18000 * 365 / 546, 5));
    });

    test('relevés en désordre, compteur qui recule, deux relevés au même instant', () {
      final summary = calculateDistanceSummarySync([
        reading(DateTime(2026, 3, 1), 1600), // en désordre : trié
        reading(DateTime(2026, 1, 1), 1000),
        reading(DateTime(2026, 4, 1), 1400), // recul de compteur (saisie erronée) : l'intervalle 1600 -> 1400 est ignoré
        reading(DateTime(2026, 5, 1), 1900),
        reading(DateTime(2026, 5, 1), 1950), // même instant : rattaché à ce jour
      ], DateTime(2026, 1, 1), endOf(DateTime(2026, 6, 30)));
      expect(summary.totalKm, closeTo(600 + 500 + 50, 1)); // 1000->1600, (1600->1400 ignoré), 1400->1900, 1900->1950 au même instant
      expect(summary.kmCurve.every((p) => p.value.isFinite && p.value >= 0), true);
    });

    test('un seul relevé, ou aucun : pas de kilomètres, pas de tendance', () {
      expect(calculateDistanceSummarySync([reading(DateTime(2026, 3, 1), 1000)], DateTime(2026, 1, 1), endOf(DateTime(2026, 6, 30))).totalKm, 0);
      final none = calculateDistanceSummarySync(<TransactionWithDetails>[], DateTime(2026, 1, 1), endOf(DateTime(2026, 6, 30)));
      expect(none.totalKm, 0);
      expect(none.trend, isNull);
    });
  });

  group('dépenses de la plage choisie', () {
    DateTime endOf(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

    test('les pleins pris autour de la période ne comptent pas, même dans le même mois que ses bornes', () {
      final transactions = <TransactionWithDetails>[
        fill(DateTime(2026, 3, 5), km: 1000, liters: 30, price: 54), // AVANT la plage (même mois) : annexe de consommation
        fill(DateTime(2026, 3, 12), km: 1500, liters: 40, price: 72), // dans la plage
        maintenance(DateTime(2026, 3, 15, 23, 30), 100), // dernier jour, tard : comprise
        fill(DateTime(2026, 3, 20), km: 2100, liters: 50, price: 90), // APRÈS la plage (même mois) : annexe de consommation
      ];
      final summary = calculateFinancialSummarySync(transactions, DateTime(2026, 3, 10), endOf(DateTime(2026, 3, 15)));
      expect(summary.totalExpenses, 172); // 72 + 100, et pas 316
      expect(summary.expenseByCategory['fuel'], 72);
      expect(summary.expenseByCategory['maintenance'], 100);
    });

    test('une transaction exactement aux bornes est comprise', () {
      final summary = calculateFinancialSummarySync([
        maintenance(DateTime(2026, 3, 10), 10), // début à minuit pile
        maintenance(DateTime(2026, 3, 15, 23, 59, 59), 20), // dernière seconde du dernier jour
        maintenance(DateTime(2026, 3, 16), 999), // lendemain : exclue
        maintenance(DateTime(2026, 3, 9, 23, 59, 59), 888), // veille : exclue
      ], DateTime(2026, 3, 10), endOf(DateTime(2026, 3, 15)));
      expect(summary.totalExpenses, 30);
    });
  });

  group('lecture réelle en base sur une plage dans le passé', () {
    late AppDatabase db;
    late CarService service;
    late int carId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      service = CarService(db);
      carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA', fuelCapacity: 50, fuelType: 'diesel'));
    });
    tearDown(() => db.close());

    Future<void> addFill(DateTime date, int km, double liters, double price) async {
      final id = await db.into(db.transactions).insert(TransactionsCompanion(
          carId: Value(carId), date: Value(date), price: Value(price), category: const Value('fuel'), kilometers: Value(km)));
      await db.into(db.fuelHistory).insert(FuelHistoryCompanion(transactionId: Value(id), fuelAmount: Value(liters), tankFull: const Value(true)));
    }

    Future<void> addMaintenance(DateTime date, double price) async {
      final id = await db.into(db.transactions).insert(TransactionsCompanion(
          carId: Value(carId), date: Value(date), price: Value(price), category: const Value('maintenance')));
      await db.into(db.maintenances).insert(MaintenancesCompanion(transactionId: Value(id), type: const Value('x')));
    }

    test('mars seul : dépenses de mars uniquement, consommation calculée grâce aux pleins qui l\'entourent', () async {
      await addFill(DateTime(2026, 2, 10), 1000, 30, 54);
      await addFill(DateTime(2026, 3, 10), 1500, 40, 72); // 8 L/100 de février à mars
      await addFill(DateTime(2026, 4, 10), 2100, 50, 90);
      await addMaintenance(DateTime(2026, 2, 28, 22), 888); // hors plage
      await addMaintenance(DateTime(2026, 3, 20), 100);
      await addMaintenance(DateTime(2026, 3, 31, 23, 30), 50); // dernier jour de la plage, tard
      await addMaintenance(DateTime(2026, 4, 1, 0, 10), 999); // hors plage

      final bounds = statPeriodBounds(StatPeriod.custom, now: DateTime(2026, 10, 9), custom: range(DateTime(2026, 3, 1), DateTime(2026, 3, 31)));
      final transactions = await service.getCarTransactionsInPeriodWithAnnexes(carId, bounds.from, bounds.to);

      final financial = calculateFinancialSummarySync(transactions, bounds.from, bounds.to);
      expect(financial.totalExpenses, 72 + 100 + 50); // les pleins de février et d'avril (annexes) et les entretiens hors plage sont exclus

      final fuel = calculateFuelSummarySync(transactions.whereType<FuelTransaction>().toList(), bounds.from, bounds.to);
      expect(fuel.consumptionCurve, hasLength(1)); // un seul mois dans la plage
      expect(fuel.consumptionCurve.single.value, greaterThan(0)); // calculable grâce aux annexes (avant : 0 sans pleins dans le mois)
      expect(fuel.avgConsumptionTotal, closeTo(8, 3));

      final distance = calculateDistanceSummarySync(transactions, bounds.from, bounds.to);
      // relevés 1000 (10 fév.), 1500 (10 mars), 2100 (10 avril) ; plage = tout mars :
      // 1er -> 10 mars = 9 jours sur les 28 du tronçon 1 (500 km) + 10 -> 31 mars = 22 jours sur les 31 du tronçon 2 (600 km)
      expect(distance.totalKm, closeTo(500 * 9 / 28 + 600 * 22 / 31, 2));
    });

    test('plage sans aucune transaction : zéros et pas de tendance, jamais d\'erreur', () async {
      final bounds = statPeriodBounds(StatPeriod.custom, now: DateTime(2026, 10, 9), custom: range(DateTime(2020, 1, 1), DateTime(2020, 2, 1)));
      final transactions = await service.getCarTransactionsInPeriodWithAnnexes(carId, bounds.from, bounds.to);
      expect(transactions, isEmpty);
      final financial = calculateFinancialSummarySync(transactions, bounds.from, bounds.to);
      expect((financial.totalExpenses, financial.totalGains, financial.monthlyAvgExpenses.isFinite), (0.0, 0.0, true));
      expect(calculateDistanceSummarySync(transactions, bounds.from, bounds.to).trend, isNull);
    });
  });
}
