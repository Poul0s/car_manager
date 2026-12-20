import 'dart:io';

import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Expense/Details/Carpooling.dart';
import 'package:car_manager/pages/Statistics/CarpoolStats.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Base de test qui applique vraiment les migrations (en debug, la vraie base efface tout à la montée de version).
class _MigrationDb extends AppDatabase {
  _MigrationDb(super.executor);

  @override
  bool get wipeOnUpgrade => false;
}

// ─── Fabriques d'objets métier (sans base) ─────────────────────
int _id = 0;

FuelTransaction fuel(DateTime date, {required double price, int? km, bool full = true, double liters = 40}) => FuelTransaction(
      Transaction(id: ++_id, carId: 1, date: date, price: price, category: 'fuel', kilometers: km),
      FuelHistoryData(transactionId: _id, fuelAmount: liters, tankFull: full, generated: false),
    );

CarpoolTransaction carpool(DateTime date, {required double km, required int passengers, required double gain, String from = 'A', String to = 'B'}) =>
    CarpoolTransaction(
      Transaction(id: ++_id, carId: 1, date: date, price: gain, category: 'carpooling', kilometers: null),
      Carpooling(transactionId: _id, distanceKm: km, passengers: passengers, departure: from, arrival: to),
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('coût du carburant au km', () {
    // 1er janvier : plein complet à 1000 km ; 15 janvier : plein partiel 20 € ; 31 janvier : plein complet à 1500 km, 50 €
    // => 500 km parcourus pour 20 + 50 = 70 € => 0,14 €/km
    final fills = <TransactionWithDetails>[
      fuel(DateTime(2026, 1, 1), price: 60, km: 1000),
      fuel(DateTime(2026, 1, 15), price: 20, full: false, liters: 12),
      fuel(DateTime(2026, 1, 31), price: 50, km: 1500),
      fuel(DateTime(2026, 3, 1), price: 80, km: 2000), // 2e segment : 500 km pour 80 € => 0,16 €/km
    ];

    test('segments entre pleins complets, pleins partiels inclus', () {
      final segments = fuelCostSegments(fills);
      expect(segments, hasLength(2));
      expect(segments[0].costPerKm, closeTo(0.14, 1e-9));
      expect(segments[1].costPerKm, closeTo(0.16, 1e-9));
    });

    test('ordre des transactions indifférent', () {
      expect(fuelCostSegments(fills.reversed).map((s) => s.costPerKm), [closeTo(0.14, 1e-9), closeTo(0.16, 1e-9)]);
    });

    test('plein complet sans kilométrage = plein partiel ; compteur incohérent ignoré', () {
      final segments = fuelCostSegments([
        fuel(DateTime(2026, 1, 1), price: 60, km: 1000),
        fuel(DateTime(2026, 1, 10), price: 30, km: null), // complet mais sans km : ajouté au coût
        fuel(DateTime(2026, 1, 20), price: 40, km: 1400),
        fuel(DateTime(2026, 1, 25), price: 10, km: 1400), // 0 km parcouru : segment ignoré
      ]);
      expect(segments, hasLength(1));
      expect(segments.single.costPerKm, closeTo(70 / 400, 1e-9));
    });

    test('pas assez de pleins : aucun segment', () {
      expect(fuelCostSegments([fuel(DateTime(2026, 1, 1), price: 60, km: 1000)]), isEmpty);
      expect(fuelCostSegments([fuel(DateTime(2026, 1, 1), price: 60, km: 1000, full: false), fuel(DateTime(2026, 2, 1), price: 60, km: 1500, full: false)]), isEmpty);
      expect(fuelCostSegments(<TransactionWithDetails>[]), isEmpty);
    });

    test('coût à une date : dans un segment, sinon le plus proche, null sans données', () {
      final segments = fuelCostSegments(fills);
      expect(costPerKmAt(DateTime(2026, 1, 10), segments), closeTo(0.14, 1e-9)); // dans le 1er
      expect(costPerKmAt(DateTime(2026, 2, 10), segments), closeTo(0.16, 1e-9)); // dans le 2e
      expect(costPerKmAt(DateTime(2025, 12, 1), segments), closeTo(0.14, 1e-9)); // avant tout : le plus proche
      expect(costPerKmAt(DateTime(2026, 6, 1), segments), closeTo(0.16, 1e-9)); // après tout : le plus proche
      expect(costPerKmAt(DateTime(2026, 1, 31), segments), closeTo(0.14, 1e-9)); // jour de plein : même jour, pas d'erreur
      expect(costPerKmAt(DateTime(2026, 1, 10), []), isNull);
    });
  });

  group('bilan covoiturage', () {
    final fills = <TransactionWithDetails>[
      fuel(DateTime(2026, 1, 1), price: 60, km: 1000),
      fuel(DateTime(2026, 1, 15), price: 20, full: false),
      fuel(DateTime(2026, 1, 31), price: 50, km: 1500), // 0,14 €/km
    ];

    test('gains, coût et solde par trajet et au total', () {
      final summary = calculateCarpoolSummary([
        ...fills,
        carpool(DateTime(2026, 1, 10), km: 100, passengers: 2, gain: 30), // essence 14 € => +16
        carpool(DateTime(2026, 1, 20), km: 50, passengers: 1, gain: 5), // essence 7 € => -2
      ]);
      expect(summary.trips, 2);
      expect(summary.totalKm, 150);
      expect(summary.totalGain, 35);
      expect(summary.tripsWithCost, 2);
      expect(summary.totalFuelCost, closeTo(21, 1e-9));
      expect(summary.net, closeTo(14, 1e-9));
      expect(summary.avgCostPerKm, closeTo(0.14, 1e-9));
      expect(summary.tripStats.map((t) => t.fuelCost), [closeTo(14, 1e-9), closeTo(7, 1e-9)]);
    });

    test('regroupement par nombre de passagers (4 et plus ensemble) et moyennes', () {
      final summary = calculateCarpoolSummary([
        ...fills,
        carpool(DateTime(2026, 1, 5), km: 100, passengers: 1, gain: 10), // 14 €
        carpool(DateTime(2026, 1, 6), km: 100, passengers: 1, gain: 20), // 14 €
        carpool(DateTime(2026, 1, 7), km: 100, passengers: 3, gain: 45), // 14 €
        carpool(DateTime(2026, 1, 8), km: 100, passengers: 4, gain: 60), // 14 €
        carpool(DateTime(2026, 1, 9), km: 100, passengers: 6, gain: 80), // 14 € : groupe « 4+ »
      ]);
      final groups = summary.byPassengers;
      expect(groups.map((g) => g.label), ['1', '3', '4+']);
      expect(groups[0].trips, 2);
      expect(groups[0].avgGain, 15);
      expect(groups[0].avgFuelCost, closeTo(14, 1e-9));
      expect(groups[0].avgNet, closeTo(1, 1e-9));
      expect(groups[2].trips, 2);
      expect(groups[2].avgGain, 70);
    });

    test('seuil de rentabilité : passagers nécessaires pour couvrir l\'essence', () {
      // 2 trajets : essence 14 € chacun ; gains 10 + 12 € pour 1 + 1 passager => 11 € / passager => 14/11 = 1,27 => 2 passagers
      final summary = calculateCarpoolSummary([
        ...fills,
        carpool(DateTime(2026, 1, 5), km: 100, passengers: 1, gain: 10),
        carpool(DateTime(2026, 1, 6), km: 100, passengers: 1, gain: 12),
      ]);
      expect(summary.avgGainPerPassenger, closeTo(11, 1e-9));
      expect(summary.avgCostPerTrip, closeTo(14, 1e-9));
      expect(summary.breakEvenPassengers, 2);
    });

    test('seuil exact : pas d\'arrondi au passager supérieur', () {
      // 7 €/passager et 14 € d'essence : exactement 2 passagers
      final summary = calculateCarpoolSummary([...fills, carpool(DateTime(2026, 1, 5), km: 100, passengers: 2, gain: 14)]);
      expect(summary.breakEvenPassengers, 2);
    });

    test('un seul passager suffit : seuil de 1 minimum', () {
      final summary = calculateCarpoolSummary([...fills, carpool(DateTime(2026, 1, 5), km: 10, passengers: 1, gain: 50)]);
      expect(summary.breakEvenPassengers, 1);
      expect(summary.net, greaterThan(0));
    });

    test('gains nuls : pas de seuil (division impossible)', () {
      final summary = calculateCarpoolSummary([...fills, carpool(DateTime(2026, 1, 5), km: 100, passengers: 2, gain: 0)]);
      expect(summary.breakEvenPassengers, isNull);
      expect(summary.net, closeTo(-14, 1e-9));
    });

    test('sans données de carburant : gains connus, coût et solde inconnus', () {
      final summary = calculateCarpoolSummary([carpool(DateTime(2026, 1, 5), km: 100, passengers: 2, gain: 30)]);
      expect(summary.trips, 1);
      expect(summary.totalGain, 30);
      expect(summary.tripsWithCost, 0);
      expect(summary.tripsWithoutCost, 1);
      expect(summary.net, isNull);
      expect(summary.avgCostPerKm, isNull);
      expect(summary.breakEvenPassengers, isNull);
      expect(summary.byPassengers.single.avgFuelCost, isNull);
    });

    test('aucun covoiturage : résumé vide', () {
      final summary = calculateCarpoolSummary(fills);
      expect(summary.trips, 0);
      expect(summary.byPassengers, isEmpty);
      expect(summary.net, isNull);
    });

    test('le coût suit l\'époque : un trajet par segment, chacun à son prix du km', () {
      final summary = calculateCarpoolSummary([
        fuel(DateTime(2026, 1, 1), price: 60, km: 1000),
        fuel(DateTime(2026, 2, 1), price: 50, km: 1500), // 0,10 €/km
        fuel(DateTime(2026, 3, 1), price: 100, km: 2000), // 0,20 €/km
        carpool(DateTime(2026, 1, 15), km: 100, passengers: 1, gain: 0), // 10 €
        carpool(DateTime(2026, 2, 15), km: 100, passengers: 1, gain: 0), // 20 €
      ]);
      expect(summary.tripStats.map((t) => t.fuelCost), [closeTo(10, 1e-9), closeTo(20, 1e-9)]);
    });

    test('un covoiturage ne perturbe pas les autres statistiques : c\'est un gain, pas une dépense', () {
      final financial = calculateFinancialSummarySync([
        ...fills,
        carpool(DateTime(2026, 1, 10), km: 100, passengers: 2, gain: 30),
      ], DateTime(2026, 1, 1), DateTime(2026, 2, 28));
      expect(financial.totalGains, 30);
      expect(financial.gainByCategory['carpooling'], 30);
      expect(financial.expenseByCategory.containsKey('carpooling'), false);
    });
  });

  group('base de données', () {
    late Directory tmp;
    late AppDatabase db;
    late CarProvider provider;
    late int carId;

    Future<int> add({required DateTime date, required String from, required String to, required double km, required int passengers, required double gain, int? forCar}) async {
      await provider.addCarpoolEntry(
        TransactionsCompanion(carId: Value(forCar ?? carId), date: Value(date), price: Value(gain), category: const Value('carpooling')),
        CarpoolingsCompanion(distanceKm: Value(km), passengers: Value(passengers), departure: Value(from), arrival: Value(to)),
      );
      return (await db.select(db.carpoolings).get()).last.transactionId;
    }

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('carpool_test');
      db = AppDatabase(NativeDatabase.memory());
      provider = CarProvider(db, CarService(db), attachmentService: AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
      carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
    });
    tearDown(() async {
      await db.close();
      await tmp.delete(recursive: true);
    });

    test('ajout, relecture comme CarpoolTransaction, modification, suppression en cascade', () async {
      final id = await add(date: DateTime(2026, 2, 1), from: 'Maison', to: 'Bureau', km: 12.5, passengers: 3, gain: 18);
      final all = await provider.reader.getCarTransactions(carId);
      final trip = all.whereType<CarpoolTransaction>().single;
      expect((trip.carpool.departure, trip.carpool.arrival, trip.carpool.distanceKm, trip.carpool.passengers), ('Maison', 'Bureau', 12.5, 3));
      expect((trip.transaction.price, trip.transaction.category, trip.transaction.kilometers), (18.0, 'carpooling', null));

      await provider.updateCarpoolEntry(
        id,
        TransactionsCompanion(carId: Value(carId), date: Value(DateTime(2026, 2, 2)), price: const Value(24), category: const Value('carpooling')),
        const CarpoolingsCompanion(distanceKm: Value(13), passengers: Value(4), departure: Value('Maison'), arrival: Value('Gare')),
      );
      final edited = (await provider.reader.getCarCarpoolHistory(carId)).single;
      expect((edited.carpool.arrival, edited.carpool.passengers, edited.transaction.price), ('Gare', 4, 24.0));
      expect(await db.select(db.transactions).get(), hasLength(1)); // modifié, pas dupliqué

      await provider.deleteTransaction(id);
      expect(await db.select(db.carpoolings).get(), isEmpty);
    });

    test('historique : par voiture, du plus récent au plus ancien', () async {
      final other = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Autre', licensePlate: 'BB', fuelCapacity: 40, fuelType: 'essence'));
      await add(date: DateTime(2026, 1, 1), from: 'A', to: 'B', km: 1, passengers: 1, gain: 1);
      await add(date: DateTime(2026, 3, 1), from: 'C', to: 'D', km: 1, passengers: 1, gain: 1);
      await add(date: DateTime(2026, 2, 1), from: 'E', to: 'F', km: 1, passengers: 1, gain: 1, forCar: other);
      expect((await provider.reader.getCarCarpoolHistory(carId)).map((t) => t.carpool.departure), ['C', 'A']);
    });

    test('trajets récents : distincts (sans tenir compte de la casse), récents d\'abord, distance et passagers du dernier', () async {
      await add(date: DateTime(2026, 1, 1), from: 'Maison', to: 'Bureau', km: 10, passengers: 1, gain: 5);
      await add(date: DateTime(2026, 1, 8), from: 'Maison', to: 'Gare', km: 4, passengers: 2, gain: 6);
      await add(date: DateTime(2026, 1, 15), from: 'maison', to: 'bureau', km: 11, passengers: 3, gain: 9); // même trajet, autre casse
      final routes = await provider.reader.getRecentCarpoolRoutes();

      expect(routes.map((r) => '${r.departure}→${r.arrival}'), ['maison→bureau', 'Maison→Gare']);
      expect((routes.first.distanceKm, routes.first.passengers, routes.first.count), (11.0, 3, 2));
      expect(routes.first.lastDate, DateTime(2026, 1, 15));
    });

    test('trajets récents : limités ; lieux connus sans doublon, récents d\'abord', () async {
      for (int i = 0; i < 12; i++) {
        await add(date: DateTime(2026, 1, 1 + i), from: 'D$i', to: 'A$i', km: 1, passengers: 1, gain: 1);
      }
      expect(await provider.reader.getRecentCarpoolRoutes(limit: 5), hasLength(5));
      final places = await provider.reader.getKnownCarpoolPlaces();
      expect(places, hasLength(24));
      expect(places.first, 'A11'); // le plus récent
      await add(date: DateTime(2026, 2, 1), from: 'a11', to: 'Nouveau', km: 1, passengers: 1, gain: 1);
      expect((await provider.reader.getKnownCarpoolPlaces()).where((p) => p.toLowerCase() == 'a11'), hasLength(1));
    });

    test('statistique de bout en bout depuis la base (pleins + covoiturages)', () async {
      Future<void> addFuel(DateTime d, double price, int km, {bool full = true}) async {
        final id = await db.into(db.transactions).insert(TransactionsCompanion(carId: Value(carId), date: Value(d), price: Value(price), category: const Value('fuel'), kilometers: Value(km)));
        await db.into(db.fuelHistory).insert(FuelHistoryCompanion(transactionId: Value(id), fuelAmount: const Value(40), tankFull: Value(full)));
      }

      await addFuel(DateTime(2026, 1, 1), 60, 1000);
      await addFuel(DateTime(2026, 1, 31), 70, 1500); // 0,14 €/km
      await add(date: DateTime(2026, 1, 10), from: 'A', to: 'B', km: 100, passengers: 2, gain: 30);

      final summary = calculateCarpoolSummary(await provider.reader.getCarTransactions(carId, dateAsc: true));
      expect(summary.net, closeTo(16, 1e-9));
    });

    test('export puis import : le covoiturage et ses détails sont conservés', () async {
      await add(date: DateTime(2026, 2, 1), from: 'Maison', to: 'Bureau', km: 12.5, passengers: 3, gain: 18);
      final exporter = ExportService(db, CarService(db), AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
      final bundle = await exporter.buildExportBundle();

      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final importer = ExportService(db2, CarService(db2), AttachmentService(db2, baseDir: Directory('${tmp.path}/store2')));
      final result = await importer.importFromBytes(bundle.bytes);
      expect(result.transactions, 1);

      final trip = (await CarService(db2).getCarTransactions(null)).whereType<CarpoolTransaction>().single;
      expect((trip.carpool.departure, trip.carpool.arrival, trip.carpool.distanceKm, trip.carpool.passengers, trip.transaction.price), ('Maison', 'Bureau', 12.5, 3, 18.0));
    });

    test('migration réelle v7 -> v8 : table créée, données existantes conservées', () async {
      final path = '${tmp.path}/v7.db';
      final raw = sqlite.sqlite3.open(path);
      raw.execute('CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, license_plate TEXT NOT NULL, brand TEXT NOT NULL, model TEXT, year INTEGER, fuel_capacity REAL NOT NULL, fuel_type TEXT NOT NULL)');
      raw.execute('CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, car_id INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE, date INTEGER NOT NULL, price REAL NOT NULL, category TEXT NOT NULL, kilometers INTEGER)');
      raw.execute("INSERT INTO cars (license_plate, brand, fuel_capacity, fuel_type) VALUES ('AA', 'Opel', 50, 'diesel')");
      raw.execute("INSERT INTO transactions (car_id, date, price, category) VALUES (1, 0, 42, 'fuel')");
      raw.execute('PRAGMA user_version = 7');
      raw.dispose();

      final migrated = _MigrationDb(NativeDatabase(File(path)));
      addTearDown(migrated.close);
      expect((await migrated.select(migrated.transactions).get()).single.price, 42);
      final columns = (await migrated.customSelect('PRAGMA table_info(carpoolings)').get()).map((r) => r.read<String>('name'));
      expect(columns, containsAll(['transaction_id', 'distance_km', 'passengers', 'departure', 'arrival']));
    }, skip: false);
  });

  group('page de saisie', () {
    late Directory tmp;
    late AppDatabase db;
    late CarProvider provider;
    late Car car;

    /// Les requêtes en base avancent en temps réel : plusieurs tours (une requête par tour) pour tout charger.
    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 4; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
    }

    Future<void> pump(WidgetTester tester, {CarpoolTransaction? transaction}) async {
      // écran haut : le formulaire entier est visible sans défilement (ListView paresseux)
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // le chargement initial (requêtes en base) est lancé en temps réel : sinon ses callbacks restent bloqués dans le faux temps de Flutter
      await tester.runAsync(() async {
        await tester.pumpWidget(ChangeNotifierProvider<CarProvider>.value(
          value: provider,
          child: MaterialApp(home: CarpoolingPage(car: car, transaction: transaction)),
        ));
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
    }

    Future<void> seedRoute(WidgetTester tester, String from, String to, double km, int passengers, DateTime date) async {
      await tester.runAsync(() => provider.addCarpoolEntry(
            TransactionsCompanion(carId: Value(car.id), date: Value(date), price: const Value(20), category: const Value('carpooling')),
            CarpoolingsCompanion(distanceKm: Value(km), passengers: Value(passengers), departure: Value(from), arrival: Value(to)),
          ));
    }

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('carpool_widget');
      db = AppDatabase(NativeDatabase.memory());
      provider = CarProvider(db, CarService(db), attachmentService: AttachmentService(db, baseDir: Directory('${tmp.path}/store')));
      final id = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Opel', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
      car = await (db.select(db.cars)..where((c) => c.id.equals(id))).getSingle();
    });
    tearDown(() async {
      await db.close();
      await tmp.delete(recursive: true);
    });

    testWidgets('champs obligatoires : erreurs affichées, rien d\'enregistré', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Requis'), findsNWidgets(4)); // départ, arrivée, distance, gains
      expect(await tester.runAsync(() => db.select(db.carpoolings).get()), isEmpty);
    });

    testWidgets('saisie complète : enregistrée, avec passagers, distance décimale (virgule) et gains', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Point de départ'), 'Maison');
      await tester.enterText(find.widgetWithText(TextFormField, 'Point d\'arrivée'), 'Bureau');
      await tester.enterText(find.widgetWithText(TextFormField, 'Distance parcourue'), '12,5');
      await tester.enterText(find.widgetWithText(TextFormField, 'Gains totaux'), '18');
      await tester.tap(find.byTooltip('Un passager de plus'));
      await tester.tap(find.byTooltip('Un passager de plus'));
      await tester.pump();
      expect(find.text('Soit 6.00 € par passager'), findsOneWidget); // 18 € / 3 passagers

      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final saved = (await tester.runAsync(() => provider.reader.getCarCarpoolHistory(car.id)))!.single;
      expect((saved.carpool.departure, saved.carpool.arrival, saved.carpool.distanceKm, saved.carpool.passengers, saved.transaction.price),
          ('Maison', 'Bureau', 12.5, 3, 18.0));
    });

    testWidgets('trajets récents : un clic préremplit lieux, distance et passagers ; inverser échange les lieux', (tester) async {
      await seedRoute(tester, 'Maison', 'Bureau', 12.5, 3, DateTime(2026, 1, 5));
      await pump(tester);

      final chip = find.textContaining('Maison → Bureau');
      expect(chip, findsOneWidget);
      await tester.tap(chip);
      await tester.pump();
      expect(find.widgetWithText(TextFormField, 'Maison'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Bureau'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '12.5'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // passagers

      await tester.tap(find.text('Inverser (retour)'));
      await tester.pump();
      final fields = tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
      expect(fields[0].controller!.text, 'Bureau');
      expect(fields[1].controller!.text, 'Maison');
    });

    testWidgets('suggestions de lieux pendant la frappe', (tester) async {
      await seedRoute(tester, 'Maison', 'Bureau', 12, 1, DateTime(2026, 1, 5));
      await seedRoute(tester, 'Gare du Nord', 'Aéroport', 40, 2, DateTime(2026, 1, 6));
      await pump(tester);

      await tester.enterText(find.widgetWithText(TextFormField, 'Point de départ'), 'gar');
      await tester.pump();
      expect(find.widgetWithText(ListTile, 'Gare du Nord'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Maison'), findsNothing);

      await tester.tap(find.widgetWithText(ListTile, 'Gare du Nord'));
      await tester.pump();
      expect(find.widgetWithText(TextFormField, 'Gare du Nord'), findsOneWidget);
    });

    testWidgets('distance nulle ou gains négatifs refusés', (tester) async {
      await pump(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Point de départ'), 'A');
      await tester.enterText(find.widgetWithText(TextFormField, 'Point d\'arrivée'), 'B');
      await tester.enterText(find.widgetWithText(TextFormField, 'Distance parcourue'), '0');
      await tester.enterText(find.widgetWithText(TextFormField, 'Gains totaux'), '-5');
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      expect(find.text('Doit être supérieure à 0'), findsOneWidget);
      expect(find.text('Doit être positif'), findsOneWidget);
    });

    testWidgets('modification : champs préremplis, enregistrement met à jour sans dupliquer', (tester) async {
      await seedRoute(tester, 'Maison', 'Bureau', 12.5, 3, DateTime(2026, 1, 5));
      final existing = (await tester.runAsync(() => provider.reader.getCarCarpoolHistory(car.id)))!.single;
      await pump(tester, transaction: existing);

      expect(find.widgetWithText(TextFormField, 'Maison'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '20'), findsOneWidget); // gains : 20 affiché sans « .0 »
      await tester.enterText(find.widgetWithText(TextFormField, 'Gains totaux'), '27');
      await tester.tap(find.text('Enregistrer'));
      await settle(tester);

      final history = (await tester.runAsync(() => provider.reader.getCarCarpoolHistory(car.id)))!;
      expect(history, hasLength(1));
      expect(history.single.transaction.price, 27);
    });
  });
}
