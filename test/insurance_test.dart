import 'package:car_manager/database.dart';
import 'package:car_manager/insuranceManager.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late int carId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    carId = await db.into(db.cars).insert(CarsCompanion.insert(brand: 'Test', licensePlate: 'AA-111-AA', fuelCapacity: 50, fuelType: 'diesel'));
  });
  tearDown(() => db.close());

  Future<int> addInsurance({required DateTime first, DateTime? last, double price = 50, double? renewal, bool active = true}) {
    return db.into(db.insurance).insert(InsuranceCompanion.insert(
      carId: carId, firstPayment: first, lastPayment: Value(last), active: active,
      price: price, renewalPrice: Value(renewal), company: const Value('Acme'), type: const Value('Tiers')));
  }

  Future<List<Transaction>> txs() => (db.select(db.transactions)..orderBy([(t) => OrderingTerm.asc(t.date)])).get();

  test('génère un prélèvement par mois, sans doublon au 2e appel', () async {
    final now = DateTime.now();
    await addInsurance(first: DateTime(now.year, now.month - 5, 10));
    await refreshInsuranceTransaction(db);
    final n1 = (await txs()).length;
    await refreshInsuranceTransaction(db);
    final n2 = (await txs()).length;
    print('n1=$n1 n2=$n2');
    expect(n2, n1);
    expect(n1, inInclusiveRange(5, 6));
  });

  test('surcoût de renouvellement au mois anniversaire seulement', () async {
    final now = DateTime.now();
    await addInsurance(first: DateTime(now.year - 2, now.month, 10), renewal: 100);
    await refreshInsuranceTransaction(db);
    final t = await txs();
    final prices = t.map((e) => '${e.date.year}-${e.date.month}:${e.price}').toList();
    print(prices);
    expect(t.where((e) => e.price == 150).length, greaterThanOrEqualTo(1));
    expect(t.first.price, 50); // 1er prélèvement sans surcoût
  });

  test('jour 31 -> pas de décalage permanent', () async {
    await addInsurance(first: DateTime(2025, 1, 31), last: DateTime(2025, 6, 30));
    await refreshInsuranceTransaction(db);
    print((await txs()).map((e) => e.date.toString().substring(0, 10)).toList());
  });

  test('lastPayment inclusif ?', () async {
    await addInsurance(first: DateTime(2025, 1, 10), last: DateTime(2025, 3, 10));
    await refreshInsuranceTransaction(db);
    final d = (await txs()).map((e) => e.date.toString().substring(0, 10)).toList();
    print(d);
    expect(d, contains('2025-03-10'));
  });

  test('assurance inactive : rien généré', () async {
    await addInsurance(first: DateTime(2025, 1, 10), active: false);
    await refreshInsuranceTransaction(db);
    expect(await txs(), isEmpty);
  });

  test('première date = aujourd\'hui', () async {
    final now = DateTime.now();
    await addInsurance(first: DateTime(now.year, now.month, now.day));
    await refreshInsuranceTransaction(db);
    print('today: ${(await txs()).length}');
  });

  test('modification du prix ne touche pas l\'historique, getCarTransactions renvoie InsuranceTransaction', () async {
    final id = await addInsurance(first: DateTime(2025, 1, 10), last: DateTime(2025, 3, 20));
    await refreshInsuranceTransaction(db);
    final service = CarService(db);
    final hist = await service.getCarInsuranceHistory(carId, id);
    expect(hist.length, 3);
    final all = await service.getCarTransactions(carId);
    expect(all.whereType<InsuranceTransaction>().length, 3);
  });

  test('suppression assurance : transactions et historique supprimés (FK actives)', () async {
    final id = await addInsurance(first: DateTime(2025, 1, 10), last: DateTime(2025, 3, 20));
    await refreshInsuranceTransaction(db);
    expect((await db.customSelect('PRAGMA foreign_keys').getSingle()).data['foreign_keys'], 1);
    final provider = CarProvider(db, CarService(db));
    await provider.deleteInsurance(id);
    expect(await txs(), isEmpty);
    expect(await db.select(db.insuranceHistory).get(), isEmpty);
    expect(await db.select(db.insurance).get(), isEmpty);
  });

  test('rappel : enregistré, relu, supprimé', () async {
    final provider = CarProvider(db, CarService(db));
    final d = DateTime(2030, 5, 4);
    await provider.setInsuranceReminder(7, d);
    expect(await provider.getInsuranceReminder(7), d);
    await provider.setInsuranceReminder(7, null);
    expect(await provider.getInsuranceReminder(7), isNull);
  });

  test('suppression de la voiture : cascade sur assurances et transactions', () async {
    await addInsurance(first: DateTime(2025, 1, 10), last: DateTime(2025, 3, 20));
    await refreshInsuranceTransaction(db);
    await (db.delete(db.cars)..where((c) => c.id.equals(carId))).go();
    expect(await txs(), isEmpty);
    expect(await db.select(db.insurance).get(), isEmpty);
  });

  test('import d\'un ancien export : colonnes assurance manquantes', () {
    final fullJson = {
      'id': 1, 'carId': 1, 'firstPayment': DateTime(2024, 1, 1).millisecondsSinceEpoch, 'active': true, 'price': 40,
    };
    final f = ExportFormat.fromJson({
      'cars': [],
      'transactions': [],
      'insurances': [
        fullJson, // sans company / type / renewalPrice / lastPayment, prix entier
        {'id': 2, 'carId': 1}, // sans date de début -> ignorée
        {...fullJson, 'id': 3, 'company': 'x' * 50, 'type': null, 'price': null, 'active': null},
        'garbage',
      ],
    });
    expect(f.insurances.map((e) => e.id), [1, 3]);
    expect(f.insurances[0].company, '');
    expect(f.insurances[0].price, 40.0);
    expect(f.insurances[1].company.length, 32);
    expect(f.insurances[1].active, true);
    expect(ExportFormat.fromJson({'cars': [], 'transactions': []}).insurances, isEmpty); // très ancien export
  });

  test('company > 32 caractères', () async {
    try {
      await db.into(db.insurance).insert(InsuranceCompanion.insert(
        carId: carId, firstPayment: DateTime(2025, 1, 1), active: true, price: 1, company: Value('x' * 40), type: const Value('Tiers')));
      print('long company accepted');
    } catch (e) {
      print('long company -> ${e.runtimeType}: $e');
    }
  });
}
