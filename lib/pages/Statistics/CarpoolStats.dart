import 'dart:math';

import 'package:car_manager/database.dart';
import 'package:flutter/material.dart';

/// Coût du carburant au kilomètre pendant une période donnée : entre deux pleins complets consécutifs
/// (avec relevé du compteur), tout le carburant acheté a servi à parcourir la distance entre les deux.
class FuelCostSegment {
  final DateTime from;
  final DateTime to;
  final double costPerKm;

  const FuelCostSegment(this.from, this.to, this.costPerKm);
}

/// Segments de coût au km, déduits des pleins (même principe que le calcul de consommation).
/// Les pleins partiels entre deux pleins complets comptent dans le segment ; un plein complet sans
/// kilométrage est traité comme un plein partiel.
List<FuelCostSegment> fuelCostSegments(Iterable<TransactionWithDetails> transactions) {
  final fuels = transactions.whereType<FuelTransaction>().toList()
    ..sort((a, b) => a.transaction.date.compareTo(b.transaction.date));

  final segments = <FuelCostSegment>[];
  var window = <FuelTransaction>[]; // premier = dernier plein complet, puis les pleins suivants

  for (final tx in fuels) {
    final isAnchor = tx.fuel.tankFull && tx.transaction.kilometers != null;
    if (window.isEmpty) {
      if (isAnchor) window.add(tx);
      continue;
    }
    if (!isAnchor) {
      window.add(tx);
      continue;
    }
    final km = tx.transaction.kilometers! - window.first.transaction.kilometers!;
    final cost = window.skip(1).fold(0.0, (sum, t) => sum + t.transaction.price) + tx.transaction.price;
    if (km > 0 && cost >= 0) {
      segments.add(FuelCostSegment(window.first.transaction.date, tx.transaction.date, cost / km));
    }
    window = [tx];
  }
  return segments;
}

/// Coût au km « à l'époque » de [date] : celui du segment qui contient ce jour, sinon du segment le plus proche.
/// null s'il n'existe aucun segment (pas assez de pleins complets avec kilométrage).
double? costPerKmAt(DateTime date, List<FuelCostSegment> segments) {
  if (segments.isEmpty) return null;
  final day = DateUtils.dateOnly(date);

  FuelCostSegment? best;
  int bestDistance = 1 << 30;
  for (final segment in segments) {
    final start = DateUtils.dateOnly(segment.from);
    final end = DateUtils.dateOnly(segment.to);
    final int distance;
    if (day.isBefore(start)) {
      distance = start.difference(day).inDays;
    } else if (day.isAfter(end)) {
      distance = day.difference(end).inDays;
    } else {
      return segment.costPerKm; // le jour est dans ce segment
    }
    if (distance < bestDistance) {
      bestDistance = distance;
      best = segment;
    }
  }
  return best!.costPerKm;
}

/// Un covoiturage et ce que son carburant a (estimé) coûté.
class CarpoolTripStat {
  final DateTime date;
  final int passengers;
  final double distanceKm;
  final double gain;
  final double? fuelCost; // null : coût du carburant inconnu à cette époque

  const CarpoolTripStat({required this.date, required this.passengers, required this.distanceKm, required this.gain, required this.fuelCost});
}

/// Bilan des trajets effectués avec un même nombre de passagers.
class CarpoolPassengerGroup {
  final int passengers; // 4 = « 4 et plus »
  final bool orMore;
  final int trips;
  final double avgGain;
  final double? avgFuelCost; // moyenne sur les trajets dont le coût est connu

  const CarpoolPassengerGroup({required this.passengers, required this.orMore, required this.trips, required this.avgGain, required this.avgFuelCost});

  String get label => orMore ? '$passengers+' : '$passengers';
  double? get avgNet => avgFuelCost == null ? null : avgGain - avgFuelCost!;
}

class CarpoolSummary {
  final List<CarpoolTripStat> tripStats;
  final int trips;
  final double totalKm;
  final double totalGain;
  final int tripsWithCost;
  final double totalFuelCost; // trajets dont le coût est connu uniquement
  final double gainOfTripsWithCost;
  final double? avgCostPerKm; // moyenne pondérée par la distance
  final double? avgGainPerPassenger; // sur les trajets dont le coût est connu
  final double? avgCostPerTrip; // idem
  final int? breakEvenPassengers; // passagers nécessaires, en moyenne, pour couvrir l'essence d'un trajet
  final List<CarpoolPassengerGroup> byPassengers;

  const CarpoolSummary({
    required this.tripStats,
    required this.trips,
    required this.totalKm,
    required this.totalGain,
    required this.tripsWithCost,
    required this.totalFuelCost,
    required this.gainOfTripsWithCost,
    required this.avgCostPerKm,
    required this.avgGainPerPassenger,
    required this.avgCostPerTrip,
    required this.breakEvenPassengers,
    required this.byPassengers,
  });

  static const CarpoolSummary empty = CarpoolSummary(
    tripStats: [], trips: 0, totalKm: 0, totalGain: 0, tripsWithCost: 0, totalFuelCost: 0, gainOfTripsWithCost: 0,
    avgCostPerKm: null, avgGainPerPassenger: null, avgCostPerTrip: null, breakEvenPassengers: null, byPassengers: [],
  );

  int get tripsWithoutCost => trips - tripsWithCost;

  /// Gains moins carburant, sur les trajets dont le coût est connu. null si aucun.
  double? get net => tripsWithCost == 0 ? null : gainOfTripsWithCost - totalFuelCost;
}

/// Plus grand regroupement affiché : « 4 passagers et plus ».
const int carpoolMaxGroup = 4;

/// Compare, pour chaque covoiturage de [transactions], ce que les passagers ont versé à ce que le carburant a coûté.
/// [transactions] doit aussi contenir les pleins (y compris ceux qui entourent la période) pour estimer le coût au km.
CarpoolSummary calculateCarpoolSummary(List<TransactionWithDetails> transactions) {
  final carpools = transactions.whereType<CarpoolTransaction>().toList();
  if (carpools.isEmpty) return CarpoolSummary.empty;

  final segments = fuelCostSegments(transactions);
  final stats = <CarpoolTripStat>[
    for (final tx in carpools)
      () {
        final costPerKm = costPerKmAt(tx.transaction.date, segments);
        return CarpoolTripStat(
          date: tx.transaction.date,
          passengers: tx.carpool.passengers,
          distanceKm: tx.carpool.distanceKm,
          gain: tx.transaction.price,
          fuelCost: costPerKm == null ? null : tx.carpool.distanceKm * costPerKm,
        );
      }(),
  ]..sort((a, b) => a.date.compareTo(b.date));

  final costed = stats.where((t) => t.fuelCost != null).toList();
  final totalFuelCost = costed.fold(0.0, (sum, t) => sum + t.fuelCost!);
  final gainOfCosted = costed.fold(0.0, (sum, t) => sum + t.gain);
  final kmOfCosted = costed.fold(0.0, (sum, t) => sum + t.distanceKm);
  final passengersOfCosted = costed.fold(0, (sum, t) => sum + t.passengers);

  final avgGainPerPassenger = passengersOfCosted > 0 ? gainOfCosted / passengersOfCosted : null;
  final avgCostPerTrip = costed.isNotEmpty ? totalFuelCost / costed.length : null;

  int? breakEven;
  if (avgGainPerPassenger != null && avgGainPerPassenger > 0 && avgCostPerTrip != null) {
    // epsilon : 2,0000000001 passagers ne doit pas devenir 3
    breakEven = max(1, (avgCostPerTrip / avgGainPerPassenger - 1e-9).ceil());
  }

  final groups = <CarpoolPassengerGroup>[];
  final keys = stats.map((t) => min(t.passengers, carpoolMaxGroup)).toSet().toList()..sort();
  for (final key in keys) {
    final inGroup = stats.where((t) => min(t.passengers, carpoolMaxGroup) == key).toList();
    final groupCosted = inGroup.where((t) => t.fuelCost != null).toList();
    groups.add(CarpoolPassengerGroup(
      passengers: key,
      orMore: key == carpoolMaxGroup,
      trips: inGroup.length,
      avgGain: inGroup.fold(0.0, (sum, t) => sum + t.gain) / inGroup.length,
      avgFuelCost: groupCosted.isEmpty ? null : groupCosted.fold(0.0, (sum, t) => sum + t.fuelCost!) / groupCosted.length,
    ));
  }

  return CarpoolSummary(
    tripStats: stats,
    trips: stats.length,
    totalKm: stats.fold(0.0, (sum, t) => sum + t.distanceKm),
    totalGain: stats.fold(0.0, (sum, t) => sum + t.gain),
    tripsWithCost: costed.length,
    totalFuelCost: totalFuelCost,
    gainOfTripsWithCost: gainOfCosted,
    avgCostPerKm: kmOfCosted > 0 ? totalFuelCost / kmOfCosted : null,
    avgGainPerPassenger: avgGainPerPassenger,
    avgCostPerTrip: avgCostPerTrip,
    breakEvenPassengers: breakEven,
    byPassengers: groups,
  );
}
