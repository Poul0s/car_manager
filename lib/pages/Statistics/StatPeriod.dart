import 'package:flutter/material.dart';

/// Périodes proposées par la page Statistiques.
enum StatPeriod {
  oneMonth('1 mois',    30),
  threeMonths('3 mois', 90),
  sixMonths('6 mois',  180),
  oneYear('1 an',      365),
  all('Tout',         null),
  custom('Personnalisée', null); // dates de début et de fin choisies par l'utilisateur

  const StatPeriod(this.label, this.days);
  final String label;
  final int? days;
}

/// Bornes [from, to] d'une période (hors « Tout », qui dépend de la première transaction).
///
/// - périodes fixes : les [StatPeriod.days] derniers jours jusqu'à [now] ;
/// - personnalisée : du début du jour de départ à la FIN du jour d'arrivée choisi (les transactions du dernier jour,
///   à n'importe quelle heure, sont comprises) ; sans plage choisie, on retombe sur 6 mois.
({DateTime from, DateTime to}) statPeriodBounds(StatPeriod period, {required DateTime now, DateTimeRange? custom}) {
  if (period == StatPeriod.custom && custom != null) {
    final start = DateUtils.dateOnly(custom.start);
    final lastDay = DateUtils.dateOnly(custom.end);
    return (from: start, to: DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59, 999));
  }
  final days = period.days ?? StatPeriod.sixMonths.days!;
  return (from: now.subtract(Duration(days: days)), to: now);
}
