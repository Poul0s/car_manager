import 'package:car_manager/database.dart';
import 'package:car_manager/fuel_analysis.dart';
import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

final _dayFormat = DateFormat('dd/MM/yyyy');

String _l100(double v) => '${v.toStringAsFixed(1)} L/100 km';

/// Analyse des pleins d'une voiture : consommation entre chaque plein complet, pleins oubliés à régulariser,
/// et récapitulatif des pleins déjà générés.
class FuelAnalysisPage extends StatelessWidget {
  const FuelAnalysisPage({super.key, required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CarProvider>();

    return FutureBuilder<List<FuelTransaction>>(
      future: provider.reader.getCarFuelHistory(car.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(appBar: AppBar(title: const Text('Analyse des pleins')), body: Center(child: Text('Erreur : ${snapshot.error}')));
        }
        if (!snapshot.hasData) {
          return Scaffold(appBar: AppBar(title: const Text('Analyse des pleins')), body: const Center(child: CircularProgressIndicator()));
        }
        final fuel = snapshot.data!;
        final segments = computeFuelSegments(fuel).reversed.toList(); // du plus récent au plus ancien
        final gaps = detectMissingFuel(fuel).reversed.toList();
        final generated = fuel.where((f) => f.fuel.generated).toList(); // déjà du plus récent au plus ancien

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Analyse des pleins'),
              bottom: TabBar(
                tabs: [
                  const Tab(text: 'Consommation'),
                  Tab(text: gaps.isEmpty ? 'À régulariser' : 'À régulariser (${gaps.length})'),
                  Tab(text: generated.isEmpty ? 'Générés' : 'Générés (${generated.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ConsumptionTab(segments: segments, gaps: gaps),
                _MissingTab(car: car, gaps: gaps),
                _GeneratedTab(car: car, generated: generated),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Consommation entre deux pleins complets ───────────────────────────────────────

class _ConsumptionTab extends StatelessWidget {
  const _ConsumptionTab({required this.segments, required this.gaps});

  final List<FuelSegment> segments;
  final List<MissingFuelGap> gaps;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const _EmptyState(
        icon: Icons.local_gas_station_outlined,
        text: 'Il faut au moins deux pleins complets avec kilométrage pour mesurer une consommation.',
      );
    }

    final totalKm = segments.fold(0, (sum, s) => sum + s.km);
    final totalLiters = segments.fold(0.0, (sum, s) => sum + s.liters);
    final average = totalLiters / totalKm * 100;
    final maxConsumption = segments.map((s) => s.consumption).reduce((a, b) => a > b ? a : b);
    // les périodes qui contiennent un plein suivant un trou suspect : leur consommation est sous-estimée
    final suspectIds = {for (final g in gaps) g.after.transaction.id};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Moyenne : ${_l100(average)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${segments.length} période${segments.length > 1 ? 's' : ''} entre pleins complets · $totalKm km · ${totalLiters.toStringAsFixed(1)} L'),
                const SizedBox(height: 4),
                Text(
                  'La consommation est mesurée de plein complet à plein complet : chaque ligne couvre la période entre un plein complet et le précédent.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final s in segments)
          _SegmentTile(
            segment: s,
            average: average,
            max: maxConsumption,
            suspect: s.fills.any((f) => suspectIds.contains(f.transaction.id)),
          ),
      ],
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({required this.segment, required this.average, required this.max, required this.suspect});

  final FuelSegment segment;
  final double average;
  final double max;
  final bool suspect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = segment.consumption;
    // au-dessus de la moyenne : la période où l'on a beaucoup consommé ressort en rouge
    final color = c > average * 1.15 ? Colors.red : (c < average * 0.85 ? Colors.green : scheme.primary);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(_l100(c), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.bold))),
                if (segment.containsGenerated)
                  const Tooltip(message: 'Contient un plein généré (estimé)', child: Icon(Icons.auto_fix_high, size: 18)),
                if (suspect)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Tooltip(message: 'Plein oublié probable : consommation sous-estimée', child: Icon(Icons.warning_amber_rounded, size: 20, color: Colors.orange)),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text('${_dayFormat.format(segment.from)} → ${_dayFormat.format(segment.to)}'),
            Text('${segment.km} km · ${segment.liters.toStringAsFixed(1)} L · ${segment.cost.toStringAsFixed(2)} €'),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: max > 0 ? c / max : 0, minHeight: 8, color: color, backgroundColor: scheme.surfaceContainerHighest),
            ),
            if (suspect)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('Un plein semble manquer dans cette période (onglet « À régulariser »).', style: TextStyle(color: Colors.orange)),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Pleins oubliés ────────────────────────────────────────────────────────────────

class _MissingTab extends StatelessWidget {
  const _MissingTab({required this.car, required this.gaps});

  final Car car;
  final List<MissingFuelGap> gaps;

  @override
  Widget build(BuildContext context) {
    if (gaps.isEmpty) {
      return const _EmptyState(
        icon: Icons.check_circle_outline,
        text: 'Aucun plein oublié détecté : aucun écart entre deux pleins ne dépasse nettement l\'habitude.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Ces pleins sont séparés par ${missingFuelRatio.toStringAsFixed(0)} fois (ou plus) la distance habituelle : un plein a sans doute été oublié. '
          'Vous pouvez le régulariser en ajoutant un ou plusieurs pleins, calculés avec la consommation moyenne d\'avant. '
          'Chaque plein ajouté est marqué « Généré ».',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final gap in gaps) _GapCard(key: ValueKey(gap.after.transaction.id), car: car, gap: gap),
      ],
    );
  }
}

class _GapCard extends StatefulWidget {
  const _GapCard({super.key, required this.car, required this.gap});

  final Car car;
  final MissingFuelGap gap;

  @override
  State<_GapCard> createState() => _GapCardState();
}

class _GapCardState extends State<_GapCard> {
  late int _count = widget.gap.suggestedCount;
  bool _saving = false;

  Future<void> _generate(List<ProposedFill> fills) async {
    setState(() => _saving = true);
    final error = await context.read<CarProvider>().addGeneratedFuelEntries(widget.car.id, fills);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error
          ? 'Impossible : ces pleins contredisent un kilométrage déjà saisi (date / compteur)'
          : '${fills.length} plein${fills.length > 1 ? 's' : ''} ajouté${fills.length > 1 ? 's' : ''}'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final gap = widget.gap;
    final fills = gap.fills(_count);
    final before = gap.before.transaction;
    final after = gap.after.transaction;
    final totalLiters = fills.fold(0.0, (sum, f) => sum + f.liters);
    final totalPrice = fills.fold(0.0, (sum, f) => sum + f.price);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${gap.km} km sans plein', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 2),
            Text('${_dayFormat.format(before.date)} (${before.kilometers} km) → ${_dayFormat.format(after.date)} (${after.kilometers} km)'),
            Text('Habituellement ~${gap.referenceKm.round()} km entre deux pleins (×${gap.ratio.toStringAsFixed(1)}) · consommation habituelle ${_l100(gap.referenceConsumption)}',
                style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(child: Text('Pleins oubliés à ajouter', style: Theme.of(context).textTheme.titleSmall)),
                IconButton(
                  tooltip: 'Moins',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                ),
                Text('$_count', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  tooltip: 'Plus',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _count < maxMissingFills ? () => setState(() => _count++) : null,
                ),
              ],
            ),
            _FillsTable(fills: fills),
            const SizedBox(height: 4),
            Text('Total ajouté : ${totalLiters.toStringAsFixed(2)} L · ${totalPrice.toStringAsFixed(2)} €', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _saving ? null : () => _generate(fills),
                icon: const Icon(Icons.auto_fix_high),
                label: Text('Ajouter ${fills.length} plein${fills.length > 1 ? 's' : ''}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aperçu : quel plein à quel kilométrage va être ajouté, tous marqués « Généré ».
class _FillsTable extends StatelessWidget {
  const _FillsTable({required this.fills});

  final List<ProposedFill> fills;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final f in fills)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.local_gas_station_outlined),
            title: Text('${f.km} km · ${f.liters.toStringAsFixed(2)} L · ${f.price.toStringAsFixed(2)} €'),
            subtitle: Text(_dayFormat.format(f.date)),
            trailing: const _GeneratedBadge(),
          ),
      ],
    );
  }
}

// ─── Récapitulatif des pleins générés ──────────────────────────────────────────────

class _GeneratedTab extends StatelessWidget {
  const _GeneratedTab({required this.car, required this.generated});

  final Car car;
  final List<FuelTransaction> generated;

  Future<void> _delete(BuildContext context, FuelTransaction tx) async {
    final provider = context.read<CarProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirer ce plein généré ?'),
        content: const Text('Le plein est supprimé : la période redevient « avec un plein manquant » tant qu\'il n\'est pas régularisé autrement.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Retirer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) await provider.deleteTransaction(tx.transaction.id);
  }

  @override
  Widget build(BuildContext context) {
    if (generated.isEmpty) {
      return const _EmptyState(icon: Icons.auto_fix_high, text: 'Aucun plein généré pour le moment.');
    }
    final totalLiters = generated.fold(0.0, (sum, f) => sum + f.fuel.fuelAmount);
    final totalPrice = generated.fold(0.0, (sum, f) => sum + f.transaction.price);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${generated.length} plein${generated.length > 1 ? 's' : ''} généré${generated.length > 1 ? 's' : ''}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${totalLiters.toStringAsFixed(2)} L estimés · ${totalPrice.toStringAsFixed(2)} €'),
                const SizedBox(height: 4),
                Text('Ces pleins ont été ajoutés par la régularisation : quantité et prix sont des estimations. Touchez-en un pour le corriger.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
        for (final tx in generated)
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_gas_station_outlined),
              title: Text('${tx.transaction.kilometers != null ? "${tx.transaction.kilometers} km" : "Kilométrage inconnu"} · ${tx.fuel.fuelAmount.toStringAsFixed(2)} L · ${tx.transaction.price.toStringAsFixed(2)} €'),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(children: [Text(_dayFormat.format(tx.transaction.date)), const SizedBox(width: 8), const _GeneratedBadge()]),
              ),
              trailing: IconButton(
                tooltip: 'Retirer',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, tx),
              ),
              onTap: () => Navigator.pushNamed(context, '/transaction/fuel', arguments: ExpensePageArguments(car: car, transaction: tx)),
            ),
          ),
      ],
    );
  }
}

// ─── Éléments communs ──────────────────────────────────────────────────────────────

/// Notation « ce plein a été généré ».
class GeneratedFuelBadge extends StatelessWidget {
  const GeneratedFuelBadge({super.key});

  @override
  Widget build(BuildContext context) => const _GeneratedBadge();
}

class _GeneratedBadge extends StatelessWidget {
  const _GeneratedBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_fix_high, size: 12, color: scheme.onTertiaryContainer),
          const SizedBox(width: 4),
          Text('Généré', style: TextStyle(fontSize: 11, color: scheme.onTertiaryContainer)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
