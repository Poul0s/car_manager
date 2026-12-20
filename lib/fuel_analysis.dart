import 'package:car_manager/database.dart';

/// Analyse des pleins : consommation entre deux pleins complets et détection des pleins oubliés.
/// Logique pure (sans base ni widget) pour rester testable.

/// Un plein avec kilométrage, du plus ancien au plus récent (à date égale, le plus petit kilométrage d'abord).
List<FuelTransaction> _sorted(Iterable<FuelTransaction> fills) => fills.toList()
  ..sort((a, b) {
    final byDate = a.transaction.date.compareTo(b.transaction.date);
    if (byDate != 0) return byDate;
    return (a.transaction.kilometers ?? 0).compareTo(b.transaction.kilometers ?? 0);
  });

double _median(List<double> values) {
  final v = [...values]..sort();
  final mid = v.length ~/ 2;
  return v.length.isOdd ? v[mid] : (v[mid - 1] + v[mid]) / 2;
}

double _round2(double value) => (value * 100).roundToDouble() / 100;

// ─── Consommation entre deux pleins complets ─────────────────────────────────────

/// Consommation mesurée entre deux pleins complets consécutifs (avec kilométrage) : le carburant consommé est la somme
/// des pleins pris après le premier, jusqu'au second inclus (les pleins partiels ou sans kilométrage entre les deux comptent).
/// Même méthode que les statistiques, pour que les chiffres concordent.
class FuelSegment {
  final FuelTransaction start;
  final FuelTransaction end;
  final List<FuelTransaction> fills; // pleins pris après [start], jusqu'à [end] inclus

  const FuelSegment(this.start, this.end, this.fills);

  int get km => end.transaction.kilometers! - start.transaction.kilometers!;
  double get liters => fills.fold(0.0, (sum, f) => sum + f.fuel.fuelAmount);
  double get consumption => liters / km * 100; // L/100 km
  double get cost => fills.fold(0.0, (sum, f) => sum + f.transaction.price);
  DateTime get from => start.transaction.date;
  DateTime get to => end.transaction.date;

  /// Un plein généré (estimé) fait partie de la période : la consommation en est en partie une estimation.
  bool get containsGenerated => fills.any((f) => f.fuel.generated);
}

/// Les périodes entre pleins complets successifs, de la plus ancienne à la plus récente.
/// Une période dont le compteur n'avance pas (kilomètres <= 0) est ignorée : sa consommation n'a pas de sens.
List<FuelSegment> computeFuelSegments(Iterable<FuelTransaction> fuel) {
  final segments = <FuelSegment>[];
  FuelTransaction? start;
  var fills = <FuelTransaction>[];

  for (final tx in _sorted(fuel)) {
    if (start == null) {
      if (tx.fuel.tankFull && tx.transaction.kilometers != null) start = tx;
      continue;
    }
    fills.add(tx);
    if (tx.fuel.tankFull && tx.transaction.kilometers != null) {
      final segment = FuelSegment(start, tx, fills);
      if (segment.km > 0) segments.add(segment);
      start = tx;
      fills = [];
    }
  }
  return segments;
}

// ─── Pleins oubliés ───────────────────────────────────────────────────────────────

/// Un trou est suspect quand les kilomètres depuis le plein précédent valent au moins ce multiple de la normale.
const double missingFuelRatio = 2.0;

/// Nombre de pleins précédents pris comme référence (« la moyenne qu'il y avait avant »).
const int _referenceWindow = 5;

/// Plus de pleins oubliés que cela d'un coup n'est pas crédible : le trou est plutôt un vrai long trajet ou une pause.
const int maxMissingFills = 9;

/// Un plein à ajouter pour combler un trou.
class ProposedFill {
  final DateTime date;
  final int km;
  final double liters;
  final double price;

  const ProposedFill({required this.date, required this.km, required this.liters, required this.price});
}

/// Deux pleins consécutifs dont l'écart de kilométrage est anormalement grand par rapport aux pleins d'avant :
/// un ou plusieurs pleins ont sans doute été oubliés entre les deux.
class MissingFuelGap {
  final FuelTransaction before;
  final FuelTransaction after;
  final double referenceKm; // kilomètres habituels entre deux pleins
  final double referenceConsumption; // L/100 km habituels (estimation des litres des pleins oubliés)
  final double pricePerLiter;

  const MissingFuelGap({
    required this.before,
    required this.after,
    required this.referenceKm,
    required this.referenceConsumption,
    required this.pricePerLiter,
  });

  int get km => after.transaction.kilometers! - before.transaction.kilometers!;

  /// Combien de fois l'écart habituel.
  double get ratio => km / referenceKm;

  /// Nombre de pleins oubliés le plus probable : 2,1× la normale = 1 plein oublié, 3× = 2, etc.
  int get suggestedCount => (ratio.round() - 1).clamp(1, maxMissingFills);

  /// Les [count] pleins qui comblent le trou : répartis régulièrement entre les deux pleins, pour la distance parcourue
  /// à la consommation habituelle, au prix au litre du plein suivant. Ce sont des pleins complets : ils referment la
  /// période de consommation (le plein suivant ne couvre plus que la dernière portion).
  List<ProposedFill> fills(int count) {
    count = count.clamp(1, maxMissingFills);
    final startKm = before.transaction.kilometers!;
    final span = after.transaction.date.difference(before.transaction.date);
    final liters = _round2(km / (count + 1) * referenceConsumption / 100);

    return [
      for (int i = 1; i <= count; i++)
        ProposedFill(
          date: before.transaction.date.add(Duration(microseconds: (span.inMicroseconds * i / (count + 1)).round())),
          km: (startKm + km * i / (count + 1)).round(),
          liters: liters,
          price: _round2(liters * pricePerLiter),
        ),
    ];
  }
}

/// Repère les trous de la saisie : chaque plein (avec kilométrage) est comparé aux [_referenceWindow] écarts qui le précèdent.
/// La médiane sert de référence : un trou non régularisé juste avant ne fausse pas la référence, et si les habitudes
/// changent vraiment la référence s'adapte au bout de quelques pleins.
/// Le premier écart n'a rien à quoi se comparer : jamais signalé.
List<MissingFuelGap> detectMissingFuel(Iterable<FuelTransaction> fuel) {
  final fills = _sorted(fuel.where((f) => f.transaction.kilometers != null));
  final gaps = <({FuelTransaction from, FuelTransaction to, int km})>[];
  final result = <MissingFuelGap>[];

  for (int i = 1; i < fills.length; i++) {
    final km = fills[i].transaction.kilometers! - fills[i - 1].transaction.kilometers!;
    if (km <= 0) continue; // compteur incohérent : ni référence ni trou

    final window = gaps.length > _referenceWindow ? gaps.sublist(gaps.length - _referenceWindow) : gaps;
    if (window.isNotEmpty) {
      final referenceKm = _median([for (final g in window) g.km.toDouble()]);
      if (km >= referenceKm * missingFuelRatio) {
        result.add(MissingFuelGap(
          before: fills[i - 1],
          after: fills[i],
          referenceKm: referenceKm,
          referenceConsumption: _referenceConsumption(window),
          pricePerLiter: fills[i].fuel.fuelAmount > 0 ? fills[i].transaction.price / fills[i].fuel.fuelAmount : 0,
        ));
      }
    }
    gaps.add((from: fills[i - 1], to: fills[i], km: km));
  }
  return result;
}

/// Consommation habituelle (L/100 km) sur les écarts de référence : médiane des écarts entre deux pleins complets (les seuls
/// fiables), à défaut de tous les écarts. 0 si rien n'est exploitable (aucun litre saisi).
double _referenceConsumption(List<({FuelTransaction from, FuelTransaction to, int km})> window) {
  double of(({FuelTransaction from, FuelTransaction to, int km}) g) => g.to.fuel.fuelAmount / g.km * 100;
  final reliable = window.where((g) => g.from.fuel.tankFull && g.to.fuel.tankFull).toList();
  final used = reliable.isNotEmpty ? reliable : window;
  return _median([for (final g in used) of(g)]);
}
