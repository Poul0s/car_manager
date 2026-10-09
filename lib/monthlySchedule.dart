import 'dart:math';

/// Date du versement du mois suivant, au même jour du mois que le premier versement ([initialDay]) :
/// un versement le 31 tombe le dernier jour des mois plus courts, sans décaler les suivants
/// (31 janv. -> 28 févr. -> 31 mars).
DateTime nextMonthlyDate(DateTime current, int initialDay) {
  final lastDayNextMonth = DateTime(current.year, current.month + 2, 0).day;
  return DateTime(current.year, current.month + 1, min(initialDay, lastDayNextMonth));
}
