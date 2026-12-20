import 'package:car_manager/database.dart';
import 'package:car_manager/fuel_analysis.dart';
import 'package:car_manager/pages/Expense/Details/FuelAnalysis.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

int _id = 0;

FuelTransaction fill(DateTime date, {int? km, required double liters, bool full = true, bool generated = false, double? price}) => FuelTransaction(
      Transaction(id: ++_id, carId: 1, date: date, price: price ?? liters * 2, category: 'fuel', kilometers: km),
      FuelHistoryData(transactionId: _id, fuelAmount: liters, tankFull: full, generated: generated),
    );

/// Un plein complet tous les 500 km, 40 L (8 L/100), prix 2 €/L, depuis le 1er janvier 2026 (un plein tous les 14 jours).
List<FuelTransaction> regular(int count) => [
      for (int i = 0; i < count; i++) fill(DateTime(2026, 1, 1).add(Duration(days: 14 * i)), km: 1000 + 500 * i, liters: 40),
    ];

Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('consommation entre pleins complets', () {
    test('une période par paire de pleins complets consécutifs', () {
      final segments = computeFuelSegments(regular(4));
      expect(segments.length, 3);
      expect(segments.first.km, 500);
      expect(segments.first.liters, 40);
      expect(segments.first.consumption, closeTo(8, 1e-9));
      expect(segments.first.cost, closeTo(80, 1e-9));
    });

    test('les pleins partiels entre deux pleins complets comptent dans la période', () {
      final segments = computeFuelSegments([
        fill(DateTime(2026, 1, 1), km: 1000, liters: 40),
        fill(DateTime(2026, 1, 10), km: 1250, liters: 20, full: false),
        fill(DateTime(2026, 1, 20), km: 1500, liters: 22),
      ]);
      expect(segments.length, 1);
      expect(segments.single.liters, 42);
      expect(segments.single.consumption, closeTo(8.4, 1e-9));
    });

    test('indépendant de l\'ordre fourni ; compteur qui n\'avance pas ignoré ; pas de plein complet = rien', () {
      expect(computeFuelSegments(regular(4).reversed).length, 3);
      expect(computeFuelSegments([
        fill(DateTime(2026, 1, 1), km: 1000, liters: 40),
        fill(DateTime(2026, 1, 5), km: 1000, liters: 40),
      ]), isEmpty);
      expect(computeFuelSegments([fill(DateTime(2026, 1, 1), km: 1000, liters: 40, full: false), fill(DateTime(2026, 2, 1), km: 1500, liters: 40, full: false)]), isEmpty);
    });

    test('un plein généré est signalé dans la période', () {
      final segments = computeFuelSegments([
        fill(DateTime(2026, 1, 1), km: 1000, liters: 40),
        fill(DateTime(2026, 1, 15), km: 1500, liters: 40, generated: true),
        fill(DateTime(2026, 1, 29), km: 2000, liters: 40),
      ]);
      expect(segments.map((s) => s.containsGenerated), [true, false]);
    });
  });

  group('détection des pleins oubliés', () {
    test('saisie régulière : rien à signaler', () => expect(detectMissingFuel(regular(8)), isEmpty));

    test('écart doublé : un plein oublié, comblé au milieu avec la consommation d\'avant', () {
      final fuel = regular(5); // 1000 … 3000 km
      final late = fill(DateTime(2026, 1, 1).add(const Duration(days: 14 * 4 + 28)), km: 4000, liters: 20); // 1000 km d'un coup, 20 L = ce qu'il y avait après le plein oublié
      final gaps = detectMissingFuel([...fuel, late]);

      expect(gaps.length, 1);
      final gap = gaps.single;
      expect(gap.before.transaction.kilometers, 3000);
      expect(gap.after, late);
      expect(gap.km, 1000);
      expect(gap.ratio, closeTo(2, 1e-9));
      expect(gap.referenceConsumption, closeTo(8, 1e-9));
      expect(gap.suggestedCount, 1);

      final proposed = gap.fills(1);
      expect(proposed.length, 1);
      expect(proposed.single.km, 3500);
      expect(proposed.single.liters, closeTo(40, 1e-9)); // 500 km à 8 L/100
      expect(proposed.single.price, closeTo(20 * 2 / 20 * 40, 1e-9)); // prix au litre du plein suivant (2 €/L)
      expect(proposed.single.date, DateTime(2026, 1, 1).add(const Duration(days: 14 * 4 + 14)));
    });

    test('trois fois la normale : deux pleins oubliés, répartis régulièrement', () {
      final fuel = [...regular(4), fill(DateTime(2026, 4, 1), km: 4000, liters: 40)]; // 2500 → 4000 : 1500 km
      final gap = detectMissingFuel(fuel).single;
      expect(gap.ratio, closeTo(3, 1e-9));
      expect(gap.suggestedCount, 2);
      final proposed = gap.fills(2);
      expect(proposed.map((f) => f.km), [3000, 3500]);
      expect(proposed.every((f) => f.liters == 40), true);
      expect(proposed[0].date.isBefore(proposed[1].date), true);
    });

    test('écart seulement un peu plus grand (< 2×) : pas un oubli', () {
      expect(detectMissingFuel([...regular(4), fill(DateTime(2026, 3, 1), km: 2400, liters: 40)]), isEmpty);
    });

    test('le premier écart n\'a pas de référence : jamais signalé', () {
      expect(detectMissingFuel([fill(DateTime(2026, 1, 1), km: 1000, liters: 40), fill(DateTime(2026, 3, 1), km: 5000, liters: 40)]), isEmpty);
    });

    test('un trou non régularisé ne fausse pas la référence des suivants (médiane)', () {
      final fuel = regular(4); // …2500
      final a = fill(DateTime(2026, 3, 1), km: 3500, liters: 20); // 1000 : trou
      final b = fill(DateTime(2026, 3, 15), km: 4000, liters: 40); // 500 : normal
      final c = fill(DateTime(2026, 3, 29), km: 5000, liters: 20); // 1000 : trou
      expect(detectMissingFuel([...fuel, a, b, c]).map((g) => g.after), [a, c]);
    });

    test('une fois le plein généré ajouté, plus rien n\'est signalé et la consommation est cohérente', () {
      final fuel = regular(5);
      final late = fill(DateTime(2026, 3, 12), km: 4000, liters: 40); // plein suivant le trou : seulement 500 km couverts
      final gap = detectMissingFuel([...fuel, late]).single;
      final generated = gap.fills(1).map((f) => fill(f.date, km: f.km, liters: f.liters, generated: true, price: f.price));
      final all = [...fuel, ...generated, late];

      expect(detectMissingFuel(all), isEmpty);
      final segments = computeFuelSegments(all);
      expect(segments.map((s) => s.consumption.toStringAsFixed(1)).toSet(), {'8.0'});
    });

    test('au plus [maxMissingFills] pleins proposés', () {
      final gap = detectMissingFuel([...regular(4), fill(DateTime(2027, 1, 1), km: 20000, liters: 40)]).single;
      expect(gap.suggestedCount, maxMissingFills);
      expect(gap.fills(50).length, maxMissingFills);
    });
  });

  group('en base', () {
    late AppDatabase db;
    late CarProvider provider;
    late int carId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      provider = CarProvider(db, CarService(db));
      carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA', fuelCapacity: 50, fuelType: 'diesel'));
    });
    tearDown(() => db.close());

    Future<void> addFill(DateTime date, int km, double liters) async {
      final id = await db.into(db.transactions).insert(TransactionsCompanion(
          carId: Value(carId), date: Value(date), price: Value(liters * 2), category: const Value('fuel'), kilometers: Value(km)));
      await db.into(db.fuelHistory).insert(FuelHistoryCompanion(transactionId: Value(id), fuelAmount: Value(liters), tankFull: const Value(true)));
    }

    test('les pleins saisis ne sont pas « générés » ; la régularisation ajoute des pleins marqués « générés »', () async {
      for (int i = 0; i < 5; i++) {
        await addFill(DateTime(2026, 1, 1).add(Duration(days: 14 * i)), 1000 + 500 * i, 40);
      }
      await addFill(DateTime(2026, 3, 12), 4000, 40);

      var fuel = await provider.reader.getCarFuelHistory(carId);
      expect(fuel.any((f) => f.fuel.generated), false);

      final gap = detectMissingFuel(fuel).single;
      expect(await provider.addGeneratedFuelEntries(carId, gap.fills(1)), false);

      fuel = await provider.reader.getCarFuelHistory(carId);
      expect(fuel.length, 7);
      final generated = fuel.where((f) => f.fuel.generated).toList();
      expect(generated.length, 1);
      expect(generated.single.transaction.kilometers, 3500);
      expect(generated.single.fuel.tankFull, true);
      expect(generated.single.fuel.fuelAmount, closeTo(40, 1e-9));
      expect(detectMissingFuel(fuel), isEmpty);
    });

    test('tout ou rien : un plein qui contredit un compteur existant n\'ajoute rien', () async {
      await addFill(DateTime(2026, 1, 1), 1000, 40);
      await addFill(DateTime(2026, 2, 1), 2000, 40);
      final conflicting = [
        ProposedFill(date: DateTime(2026, 1, 10), km: 1300, liters: 20, price: 40),
        ProposedFill(date: DateTime(2026, 1, 20), km: 900, liters: 20, price: 40), // compteur à l'envers
      ];
      expect(await provider.addGeneratedFuelEntries(carId, conflicting), true);
      expect((await provider.reader.getCarFuelHistory(carId)).length, 2);
    });

    test('un export d\'avant la régularisation (sans « generated ») se relit : plein saisi à la main', () {
      final json = {
        'type': 'fuel',
        'transaction': Transaction(id: 1, carId: 1, date: DateTime(2026, 1, 1), price: 50, category: 'fuel', kilometers: 1000).toJson(),
        'fuel': {'transactionId': 1, 'fuelAmount': 30.0, 'tankFull': true},
      };
      final tx = TransactionWithDetails.fromJson(json) as FuelTransaction;
      expect(tx.fuel.generated, false);
      // et le format actuel garde la marque
      final back = TransactionWithDetails.fromJson(FuelTransaction(tx.transaction, tx.fuel.copyWith(generated: true)).toJson()) as FuelTransaction;
      expect(back.fuel.generated, true);
    });
  });

  group('écran d\'analyse', () {
    late AppDatabase db;
    late CarProvider provider;
    late Car car;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      provider = CarProvider(db, CarService(db));
      final carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA', fuelCapacity: 50, fuelType: 'diesel'));
      car = (await db.select(db.cars).get()).single;
      for (final (i, km, liters) in [(0, 1000, 40.0), (1, 1500, 40.0), (2, 2000, 40.0), (3, 2500, 40.0), (4, 3000, 40.0), (6, 4000, 40.0)]) {
        final id = await db.into(db.transactions).insert(TransactionsCompanion(
            carId: Value(carId), date: Value(DateTime(2026, 1, 1).add(Duration(days: 14 * i))), price: Value(liters * 2), category: const Value('fuel'), kilometers: Value(km)));
        await db.into(db.fuelHistory).insert(FuelHistoryCompanion(transactionId: Value(id), fuelAmount: Value(liters), tankFull: const Value(true)));
      }
    });
    tearDown(() => db.close());

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(ChangeNotifierProvider<CarProvider>.value(value: provider, child: MaterialApp(home: FuelAnalysisPage(car: car))));
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await settle(tester);
    }

    testWidgets('consommation par période, trou signalé, régularisation puis récapitulatif « Généré »', (tester) async {
      await pump(tester);

      // onglet consommation : une ligne par plein complet depuis le précédent ; la période avec un plein oublié paraît sous-estimée (4,0)
      expect(find.text('Moyenne : 6.7 L/100 km'), findsOneWidget);
      expect(find.text('8.0 L/100 km'), findsNWidgets(4));
      expect(find.text('4.0 L/100 km'), findsOneWidget);
      expect(find.byTooltip('Plein oublié probable : consommation sous-estimée'), findsOneWidget);
      expect(find.text('À régulariser (1)'), findsOneWidget);
      expect(find.text('Générés'), findsOneWidget);

      // onglet à régulariser : aperçu du plein proposé
      await tester.tap(find.text('À régulariser (1)'));
      await settle(tester);
      expect(find.text('1000 km sans plein'), findsOneWidget);
      expect(find.textContaining('3500 km'), findsOneWidget);
      expect(find.text('Généré'), findsOneWidget);

      await tester.tap(find.text('Ajouter 1 plein'));
      await settle(tester);

      // plus rien à régulariser ; le plein apparaît dans les générés
      expect(find.text('À régulariser'), findsOneWidget);
      expect(find.text('Générés (1)'), findsOneWidget);
      await tester.tap(find.text('Générés (1)'));
      await settle(tester);
      expect(find.text('1 plein généré'), findsOneWidget);
      expect(find.textContaining('3500 km'), findsOneWidget);
      expect(find.text('Généré'), findsOneWidget);
    });
  });
}
