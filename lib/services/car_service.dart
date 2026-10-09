import 'package:car_manager/database.dart';
import 'package:drift/drift.dart';

class CarService {
  final AppDatabase _db;

  CarService(this._db);

  Future<List<Car>> getAllCars() async {
    return await _db.select(_db.cars).get();
  }


  Future<List<TransactionWithDetails>> getCarTransactions(int? carId, {DateTime? from, DateTime? to, bool dateAsc = false}) async {
    Expression<bool> filter = carId != null ? _db.transactions.carId.equals(carId) : Constant(true);
    if (from != null) {
      filter = filter & _db.transactions.date.isBiggerOrEqual(Constant(from));
    }
    if (to != null) {
      filter = filter & _db.transactions.date.isSmallerOrEqual(Constant(to));
    }
    final r = await (_db.select(_db.transactions)
        .join([
          leftOuterJoin(
            _db.fuelHistory,
            _db.fuelHistory.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.maintenances,
            _db.maintenances.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.insuranceHistory,
            _db.insuranceHistory.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.repairs,
            _db.repairs.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.carpoolings,
            _db.carpoolings.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.fuelAllowanceHistory,
            _db.fuelAllowanceHistory.transactionId.equalsExp(_db.transactions.id),
          ),
          leftOuterJoin(
            _db.bonuses,
            _db.bonuses.transactionId.equalsExp(_db.transactions.id),
          ),
      // ... ici ajouter pour autre type

        ])..where(filter)..orderBy([
          dateAsc ? OrderingTerm.asc(_db.transactions.date) : OrderingTerm.desc(_db.transactions.date)
          ])).get();


    return r.map((row) {
      final transaction = row.readTable(_db.transactions);
      final fuel = row.readTableOrNull(_db.fuelHistory);
      final maintenance = row.readTableOrNull(_db.maintenances);
      final insuranceHist = row.readTableOrNull(_db.insuranceHistory);
      final repair = row.readTableOrNull(_db.repairs);
      final carpool = row.readTableOrNull(_db.carpoolings);
      final fuelAllowance = row.readTableOrNull(_db.fuelAllowanceHistory);
      final bonus = row.readTableOrNull(_db.bonuses);
      // ... ici ajouter pour autre type

      if (fuel != null) {
        return FuelTransaction(transaction, fuel);
      }
      if (maintenance != null) return MaintenanceTransaction(transaction, maintenance);
      if (insuranceHist != null) return InsuranceTransaction(transaction, insuranceHist);
      if (repair != null) return RepairTransaction(transaction, repair);
      if (carpool != null) return CarpoolTransaction(transaction, carpool);
      if (fuelAllowance != null) return FuelAllowanceTransaction(transaction, fuelAllowance);
      if (bonus != null) return BonusTransaction(transaction, bonus);
      // ... ici ajouter pour autre type
      return RawTransaction(transaction);
    }).toList();
  }


  Future<List<TransactionWithDetails>> getCarTransactionsInPeriodWithAnnexes(int carId, DateTime from, DateTime to) async {
    List<TransactionWithDetails> transactions = await getCarTransactions(carId, from: from, to: to, dateAsc: true); // on recup les transac dans la period
    
    // on recup le dernier plein avant la periode
    final fullFuelBefore = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])
    ..where(_db.transactions.carId.equals(carId) & _db.transactions.date.isSmallerThan(Constant(from)))
    ..orderBy([OrderingTerm.desc(_db.transactions.date)])
    ..limit(1)
    ).get();
    // on recup tous les fuelTransac sans le plein entre le dernier plein avant la periode et le premier plein pendant la periode
    if (fullFuelBefore.isNotEmpty) {
      final transaction = fullFuelBefore.first.readTable(_db.transactions);
      final fuel = fullFuelBefore.first.readTable(_db.fuelHistory);

      final fuelBeforeBetween = await (_db.select(_db.fuelHistory).join([
        innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
      ])
      ..where(_db.transactions.carId.equals(carId)
        & _db.transactions.date.isBiggerThan(Constant(transaction.date)) & _db.transactions.date.isSmallerThan(Constant(from)))
      ..orderBy([OrderingTerm.asc(_db.transactions.date)])
      ).get();

      transactions.insert(0, FuelTransaction(transaction, fuel));
      transactions.insertAll(1, fuelBeforeBetween.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))));
    }

    // on recup le premier plein après la periode
    final fullFuelAfter = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])
    ..where(_db.transactions.carId.equals(carId) & _db.transactions.date.isBiggerThan(Constant(to)))
    ..orderBy([OrderingTerm.asc(_db.transactions.date)])
    ..limit(1)
    ).get();
    // on recup tous les fuelTransac sans le plein entre le premier plein apres la periode et le dernier plein pendant la periode
    if (fullFuelAfter.isNotEmpty) {
      final transaction = fullFuelAfter.first.readTable(_db.transactions);
      final fuel = fullFuelAfter.first.readTable(_db.fuelHistory);

      final fuelAfterBetween = await (_db.select(_db.fuelHistory).join([
        innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
      ])
      ..where(_db.transactions.carId.equals(carId)
        & _db.transactions.date.isBiggerThan(Constant(to)) & _db.transactions.date.isSmallerThan(Constant(transaction.date)))
      ..orderBy([OrderingTerm.asc(_db.transactions.date)])
      ).get();

      transactions.addAll(fuelAfterBetween.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))));
      transactions.add(FuelTransaction(transaction, fuel));
    }

    final transacWithKmBefore = await (_db.select(_db.transactions)
      ..where((t) => t.carId.equals(carId)
        & t.kilometers.isNotNull()
        & t.date.isSmallerThan(Constant(from)))
      ..orderBy([(t) => OrderingTerm.desc(t.date)])..limit(1)
      ).get();
    if (transacWithKmBefore.isNotEmpty) {
      final transaction = transacWithKmBefore.first;
      int insertIndex = transactions.indexWhere((t) => t.transaction.date.isAfter(transaction.date) || t.transaction.id == transaction.id);
      if (insertIndex == -1 || transactions[insertIndex].transaction.id != transaction.id) {
        if (insertIndex == -1) insertIndex = transactions.length; // should not happen
        transactions.insert(insertIndex, RawTransaction(transaction));
      }
    }

    final transacWithKmAfter = await (_db.select(_db.transactions)
      ..where((t) => t.carId.equals(carId)
        & t.kilometers.isNotNull()
        & t.date.isBiggerThan(Constant(to)))
      ..orderBy([(t) => OrderingTerm.asc(t.date)])..limit(1)
      ).get();
    if (transacWithKmAfter.isNotEmpty) {
      final transaction = transacWithKmAfter.first;
      int insertIndex = transactions.length;
      while (insertIndex > 0 && (transactions[insertIndex - 1].transaction.date.isAfter(transaction.date) || transactions[insertIndex - 1].transaction.id == transaction.id)) {
        insertIndex--;
      }
      if (transactions[insertIndex].transaction.id != transaction.id) {
        transactions.insert(insertIndex, RawTransaction(transaction));
      }
    }

    
    
    return transactions;
  }


  Future<List<FuelTransaction>> getCarFuelHistory(int carId) async {
    final r = await (_db.select(_db.fuelHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelHistory.transactionId))
    ])..where(_db.transactions.carId.equals(carId))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.kilometers)])).get();

    return r.map((row) => FuelTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelHistory))).toList();
  }



  Future<List<MaintenanceTransaction>> getCarMaintenanceHistory(int carId, String? type) async {
    final r = await (_db.select(_db.maintenances).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.maintenances.transactionId))
    ])..where(_db.transactions.carId.equals(carId) & (type == null ? Constant(true) : _db.maintenances.type.equals(type)))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.kilometers)])).get();

    return r.map((row) => MaintenanceTransaction(row.readTable(_db.transactions), row.readTable(_db.maintenances))).toList();
  }

  Future<List<InsuranceTransaction>> getCarInsuranceHistory(int carId, int? insuranceId) async {
    final r = await (_db.select(_db.insuranceHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.insuranceHistory.transactionId))
    ])..where(_db.transactions.carId.equals(carId) & (insuranceId == null ? Constant(true) : _db.insuranceHistory.insuranceId.equals(insuranceId)))..orderBy([OrderingTerm.desc(_db.transactions.date)])).get();

    return r.map((row) => InsuranceTransaction(row.readTable(_db.transactions), row.readTable(_db.insuranceHistory))).toList();
  }

  Future<List<RepairTransaction>> getCarRepairHistory(int carId) async {
    final r = await (_db.select(_db.repairs).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.repairs.transactionId))
    ])..where(_db.transactions.carId.equals(carId))..orderBy([OrderingTerm.desc(_db.transactions.date)])).get();

    return r.map((row) => RepairTransaction(row.readTable(_db.transactions), row.readTable(_db.repairs))).toList();
  }

  Future<List<BonusTransaction>> getCarBonusHistory(int carId) async {
    final r = await (_db.select(_db.bonuses).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.bonuses.transactionId))
    ])..where(_db.transactions.carId.equals(carId))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.id)])).get();

    return r.map((row) => BonusTransaction(row.readTable(_db.transactions), row.readTable(_db.bonuses))).toList();
  }

  Future<List<FuelAllowance>> getCarFuelAllowances(int carId) {
    return (_db.select(_db.fuelAllowances)
      ..where((a) => a.carId.equals(carId))
      ..orderBy([(a) => OrderingTerm.desc(a.firstPayment)])).get();
  }

  /// Versements générés d'une prime, du plus récent au plus ancien.
  Future<List<FuelAllowanceTransaction>> getFuelAllowanceHistory(int allowanceId) async {
    final r = await (_db.select(_db.fuelAllowanceHistory).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.fuelAllowanceHistory.transactionId))
    ])..where(_db.fuelAllowanceHistory.allowanceId.equals(allowanceId))..orderBy([OrderingTerm.desc(_db.transactions.date)])).get();

    return r.map((row) => FuelAllowanceTransaction(row.readTable(_db.transactions), row.readTable(_db.fuelAllowanceHistory))).toList();
  }

  Future<List<CarpoolTransaction>> getCarCarpoolHistory(int carId) async {
    final r = await (_db.select(_db.carpoolings).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.carpoolings.transactionId))
    ])..where(_db.transactions.carId.equals(carId))..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.id)])).get();

    return r.map((row) => CarpoolTransaction(row.readTable(_db.transactions), row.readTable(_db.carpoolings))).toList();
  }

  /// Trajets de covoiturage distincts (départ → arrivée) déjà effectués, du plus récent au plus ancien, pour aider à la saisie.
  /// Toutes voitures confondues : un trajet habituel ne dépend pas du véhicule.
  Future<List<CarpoolRoute>> getRecentCarpoolRoutes({int limit = 8}) async {
    final r = await (_db.select(_db.carpoolings).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.carpoolings.transactionId))
    ])..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.id)])).get();

    final routes = <String, CarpoolRoute>{};
    for (final row in r) {
      final carpool = row.readTable(_db.carpoolings);
      final date = row.readTable(_db.transactions).date;
      final key = '${carpool.departure.toLowerCase()}→${carpool.arrival.toLowerCase()}';
      final known = routes[key];
      if (known == null) {
        // la première rencontrée est la plus récente : sa distance et son nombre de passagers servent de préremplissage
        routes[key] = CarpoolRoute(departure: carpool.departure, arrival: carpool.arrival, distanceKm: carpool.distanceKm, passengers: carpool.passengers, lastDate: date, count: 1);
      } else {
        routes[key] = known.withOneMoreTrip();
      }
    }
    return routes.values.take(limit).toList();
  }

  /// Tous les lieux déjà saisis (départs et arrivées), du plus récemment utilisé au plus ancien, sans doublon.
  Future<List<String>> getKnownCarpoolPlaces() async {
    final r = await (_db.select(_db.carpoolings).join([
      innerJoin(_db.transactions, _db.transactions.id.equalsExp(_db.carpoolings.transactionId))
    ])..orderBy([OrderingTerm.desc(_db.transactions.date), OrderingTerm.desc(_db.transactions.id)])).get();

    final seen = <String>{};
    final places = <String>[];
    for (final row in r) {
      final carpool = row.readTable(_db.carpoolings);
      for (final place in [carpool.arrival, carpool.departure]) {
        if (seen.add(place.toLowerCase())) places.add(place);
      }
    }
    return places;
  }

  Future<List<RepairItem>> getRepairItems(int transactionId) {
    return (_db.select(_db.repairItems)..where((i) => i.transactionId.equals(transactionId))..orderBy([(i) => OrderingTerm.asc(i.id)])).get();
  }

  Future<List<InsuranceData>> getCarInsurances(int carId) async {
    final r = await (_db.select(_db.insurance)..where((i) => i.carId.equals(carId))..orderBy([(i) => OrderingTerm.desc(i.active), (i) => OrderingTerm.desc(i.lastPayment)])).get();
    return r;
  }
}

/// Trajet de covoiturage déjà effectué (suggestion de saisie).
class CarpoolRoute {
  final String departure;
  final String arrival;
  final double distanceKm;
  final int passengers;
  final DateTime lastDate;
  final int count;

  const CarpoolRoute({required this.departure, required this.arrival, required this.distanceKm, required this.passengers, required this.lastDate, required this.count});

  CarpoolRoute withOneMoreTrip() =>
      CarpoolRoute(departure: departure, arrival: arrival, distanceKm: distanceKm, passengers: passengers, lastDate: lastDate, count: count + 1);
}
