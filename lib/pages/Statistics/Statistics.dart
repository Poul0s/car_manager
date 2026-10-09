// ============================================================
// stats_page.dart
// Page Statistiques — widget principal
// ============================================================
// Placez ce fichier dans lib/pages/stats_page.dart
//
// Dépendances pubspec.yaml à ajouter :
//   fl_chart: ^0.68.0
//   shared_preferences: ^2.2.0
// ============================================================

import 'dart:math';

import 'package:car_manager/pages/Statistics/CarpoolStats.dart';
import 'package:car_manager/pages/Statistics/StatCalculator.dart';
import 'package:car_manager/pages/Statistics/StatPeriod.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_manager/pages/Statistics/StatsModel.dart';

import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/widget/VehicleSelector.dart';

// ─── Palette de couleurs ────────────────────────────────────
const _kGreen     = Color(0xFF1D9E75);
// const _kGreenLight= Color(0xFFE1F5EE);
// const _kGreenDark = Color(0xFF0F6E56);
const _kPurple    = Color(0xFF534AB7);
const _kRed       = Color(0xFFE24B4A);
const _kAmber     = Color(0xFFEF9F27);
// const _kGray      = Color(0xFF888780);
// const _kSurface   = Color(0xFFF8F7F5);

const _kBorder    = Color(0xFFE5E4E0); // keep

// ─── Périodes disponibles ───────────────────────────────────
// ============================================================
// Widget principal
// ============================================================
class StatsPage extends StatefulWidget {
  // ──────────────────────────────────────────────────────────
  // 🔧 POINT D'INTÉGRATION
  // Passez ici votre service ou votre liste de véhicules
  // depuis votre provider / BLoC habituel.
  // ──────────────────────────────────────────────────────────
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  // ─── État ────────────────────────────────────────────────
  List<Car> _vehicles    = [];
  int? _selectedVehicleId;            // todo null = tous
  StatPeriod _period         = StatPeriod.sixMonths;
  DateTimeRange? _customRange;           // plage choisie pour la période « Personnalisée"
  Set<String> _favorites     = {};       // IDs de sections favorites

  // Données calculées
  FinancialSummary? _financial;
  FuelSummary?      _fuel;
  DistanceSummary?  _distance;
  CarpoolSummary?   _carpool;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    _favorites = prefs.getStringList('stat_favorites')?.toSet() ?? {};
    //_vehicles  = await widget.service.fetchVehicles();
    _vehicles = context.read<CarProvider>().cars;
    if (_vehicles.isNotEmpty) _selectedVehicleId = _vehicles.first.id;
    await _reload();
  }

  /// Texte de la puce « Personnalisée » : les dates choisies une fois la plage définie.
  String _customLabel() {
    final range = _customRange;
    if (range == null) return StatPeriod.custom.label;
    final format = DateFormat('dd/MM/yy');
    return '${format.format(range.start)} → ${format.format(range.end)}';
  }

  /// Sélecteur de la date de début et de fin des statistiques.
  Future<void> _pickCustomRange() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: _customRange ?? DateTimeRange(start: today.subtract(const Duration(days: 180)), end: today),
      helpText: 'Période des statistiques',
      saveText: 'Valider',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _customRange = picked;
      _period = StatPeriod.custom;
    });
    _reload();
  }

  Future<void> _reload() async {
    if (!mounted || _selectedVehicleId == null) return;
    setState(() => _loading = true);

    late DateTime from;
    late DateTime to;
    late List<TransactionWithDetails> transacs;

    if (_period == StatPeriod.all) {
      to   = DateTime.now();
      transacs = await context.read<CarProvider>().reader.getCarTransactions(_selectedVehicleId!, dateAsc: true);
      from = transacs.isEmpty ? to : transacs.first.transaction.date;
    } else {
      final bounds = statPeriodBounds(_period, now: DateTime.now(), custom: _customRange);
      from = bounds.from;
      to   = bounds.to;
      transacs = await context.read<CarProvider>().reader.getCarTransactionsInPeriodWithAnnexes(_selectedVehicleId!, from, to);
    }



    final statSummary = await calculateStatsSummary(transacs, from, to);

    if (!mounted) return;
    setState(() {
      _financial = statSummary.financial;
      _fuel      = statSummary.fuel;
      _distance  = statSummary.distance;
      _carpool   = statSummary.carpool;
      _loading   = false;
    });
  }

  Future<void> _toggleFavorite(String sectionId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favorites.contains(sectionId)) {
        _favorites.remove(sectionId);
      } else {
        _favorites.add(sectionId);
      }
    });
    await prefs.setStringList('stat_favorites', _favorites.toList());
  }

  bool _isFav(String id) => _favorites.contains(id);

  // ─── Build ────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildPeriodBar(),
            VehicleSelector(vehicles: _vehicles, selectedVehicleId: _selectedVehicleId, onVehicleSelected: (int? vehicleId) {
              setState(() => _selectedVehicleId = vehicleId);
              _reload();
            },),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: _kGreen))
                  : RefreshIndicator(
                      onRefresh: _reload,
                      color: _kGreen,
                      child: _buildContent(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
  // ─── Chips de période ────────────────────────────────────
  Widget _buildPeriodBar() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: StatPeriod.values.map((p) {
          final active = p == _period;
          final isCustom = p == StatPeriod.custom;
          return GestureDetector(
            onTap: () {
              if (isCustom) {
                _pickCustomRange(); // même quand elle est déjà active : permet de changer les dates
                return;
              }
              setState(() => _period = p);
              _reload();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color:  active ? const Color.fromARGB(66, 76, 175, 79) : Colors.transparent,
                border: Border.all(color: active ? Colors.lightGreen : Colors.grey),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCustom) ...[
                      Icon(Icons.date_range, size: 14, color: active ? Colors.lightGreen : Colors.grey.shade600),
                      const SizedBox(width: 6),
                    ],
                    Text(isCustom ? _customLabel() : p.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: active ? Colors.lightGreen : Colors.grey.shade600,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        )),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Sélecteur véhicule ───────────────────────────────────


  // ─── Contenu scrollable ───────────────────────────────────
  Widget _buildContent() {
    // Sections ordonnées : favoris en premier
    final sections = <_Section>[
      if (_fuel != null)
        _Section(id: 'fuel',     widget: _buildFuelCard()),
      if (_financial != null)
        _Section(id: 'finance',  widget: _buildFinanceCard()),
      if (_distance != null)
        _Section(id: 'distance', widget: _buildDistanceCard()),
      if (_carpool != null)
        _Section(id: 'carpool', widget: _buildCarpoolCard()),
      if (_financial != null) ...[
          _Section(id: 'repartition', widget: _buildRepartitionCard()),
          _Section(id: 'expense_category', widget: _buildExpenseCategoryCard()),
          _Section(id: 'gain_category', widget: _buildGainCategoryCard()),
      ]
    ];

    final favs    = sections.where((s) => _isFav(s.id)).toList();
    final nonFavs = sections.where((s) => !_isFav(s.id)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (favs.isNotEmpty) ...[
          _buildFavoritesHeader(),
          const SizedBox(height: 8),
          ...favs.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12), child: s.widget)),
          _buildSectionDivider('Autres statistiques'),
        ],
        ...nonFavs.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 12), child: s.widget)),
        const SizedBox(height: 24),
      ],
    );
  }

  // ─── Header favoris ───────────────────────────────────────
  Widget _buildFavoritesHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFAEEDA),
        border: Border.all(color: const Color(0xFFFAC775)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, size: 16, color: _kAmber),
          const SizedBox(width: 6),
          const Text('Favoris',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF854F0B))),
        ],
      ),
    );
  }

  Widget _buildSectionDivider(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: _kBorder, height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          ),
          Expanded(child: Divider(color: _kBorder, height: 1)),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  // CARDS STATISTIQUES
  // ════════════════════════════════════════════════════════

  // ─── Card Consommation carburant ─────────────────────────
  Widget _buildFuelCard() {
    final f = _fuel!;
    return _StatCard(
      sectionId: 'fuel',
      isFav: _isFav('fuel'),
      onFavTap: () => _toggleFavorite('fuel'),
      icon: Icons.local_gas_station_outlined,
      iconColor: _kGreen,
      title: 'Carburant',
      kpis: [
        // aucune consommation mesurée sur la période : « — » (« 0.0 L/100 » laisserait croire qu'on n'a rien consommé)
        _KpiData('Moyenne totale',   f.avgConsumptionTotal > 0 ? '${f.avgConsumptionTotal.toStringAsFixed(1)} L/100' : '—',   f.trend, invertTrend: true),
        // _KpiData('6 derniers mois',  '${f.avgConsumption6Months.toStringAsFixed(1)} L/100', f.trend),
        // _KpiData('Total carburant',  '${f.totalSpentOnFuel.toStringAsFixed(0)} €',           null),
      ],
      chart: f.consumptionCurve.length >= 2
          ? _LineChartWidget(
              points: f.consumptionCurve,
              lineColor: _kGreen,
              label: 'L/100km',
            )
          : const _NoDataWidget(),
    );
  }

  // ─── Card Finances ────────────────────────────────────────
  Widget _buildFinanceCard() {
    final f = _financial!;
    return _StatCard(
      sectionId: 'finance',
      isFav: _isFav('finance'),
      onFavTap: () => _toggleFavorite('finance'),
      icon: Icons.show_chart_rounded,
      iconColor: _kPurple,
      title: 'Finances',
      kpis: [
        _KpiData('Dépenses moy./mois', '${f.monthlyAvgExpenses.toStringAsFixed(0)} €', null),
        _KpiData('Gains moy./mois',    '${f.monthlyAvgGains.toStringAsFixed(0)} €',    null),
        _KpiData('Solde total',
            '${f.balance >= 0 ? '+' : ''}${f.balance.toStringAsFixed(0)} €', null),
      ],
      chart: f.expenseCurve.length >= 2
          ? _MultiLineChartWidget(
              expenses: f.expenseCurve,
              gains:    f.gainCurve,
              balance:  f.balanceCurve,
            )
          : const _NoDataWidget(),
    );
  }

  // ─── Card Distance ────────────────────────────────────────
  Widget _buildDistanceCard() {
    final d = _distance!;
    return _StatCard(
      sectionId: 'distance',
      isFav: _isFav('distance'),
      onFavTap: () => _toggleFavorite('distance'),
      icon: Icons.route_outlined,
      iconColor: const Color(0xFFD85A30),
      title: 'Kilométrage',
      kpis: [
        _KpiData('Total période',    '${d.totalKm.toStringAsFixed(0)} km', null),
        _KpiData('Moy. mensuelle',   '${d.monthlyAvgKm.toStringAsFixed(0)} km', d.trend),
      ],
      chart: d.kmCurve.length >= 2
          ? _HistoBarChartWidget(points: d.kmCurve, barColor: const Color(0xFFD85A30))
          : const _NoDataWidget(),
    );
  }

  // ─── Card Covoiturage : les passagers ont-ils payé plus que l'essence ? ─────
  Widget _buildCarpoolCard() {
    final c = _carpool!;
    final net = c.net;
    return _StatCard(
      sectionId: 'carpool',
      isFav: _isFav('carpool'),
      onFavTap: () => _toggleFavorite('carpool'),
      icon: Icons.people_alt_outlined,
      iconColor: _kGreen,
      title: 'Covoiturage',
      kpis: c.trips == 0
          ? []
          : [
              _KpiData('Gains', '${c.totalGain.toStringAsFixed(0)} €', null),
              _KpiData('Essence estimée', c.tripsWithCost == 0 ? '—' : '${c.totalFuelCost.toStringAsFixed(0)} €', null),
              _KpiData('Solde', net == null ? '—' : '${net >= 0 ? '+' : ''}${net.toStringAsFixed(0)} €', null),
              _KpiData('Trajets', '${c.trips} · ${c.totalKm.toStringAsFixed(0)} km', null),
            ],
      chart: c.trips == 0 ? const _NoDataWidget() : _CarpoolBarChart(groups: c.byPassengers),
      chartHeight: 170,
      footer: c.trips == 0 ? null : _CarpoolInsight(summary: c),
    );
  }

  // ─── Card Répartition dépenses ────────────────────────────
  Widget _buildRepartitionCard() {
    final f = _financial!;
    return _StatCard(
      sectionId: 'repartition',
      isFav: _isFav('repartition'),
      onFavTap: () => _toggleFavorite('repartition'),
      icon: Icons.pie_chart_outline_rounded,
      iconColor: _kAmber,
      title: 'Répartition des dépenses',
      kpis: [],
      chart: _PieChartWidget(data: f.expenseByCategory),
    );
  }

  // ─── bar chart expense category ────────────────────────────
  Widget _buildExpenseCategoryCard() {
    final f = _financial!;
    return _StatCard(
      sectionId: 'expense_category',
      isFav: _isFav('expense_category'),
      onFavTap: () => _toggleFavorite('expense_category'),
      icon: Icons.bar_chart_rounded,
      iconColor: _kAmber,
      title: 'Dépenses par catégorie',
      kpis: [],
      chart: _BarChartWidget(points: f.expenseByCategory, barColors: [_kGreen, _kPurple, _kRed, _kAmber]),
    );
  }
  Widget _buildGainCategoryCard() {
    final f = _financial!;
    return _StatCard(
      sectionId: 'gain_category',
      isFav: _isFav('gain_category'),
      onFavTap: () => _toggleFavorite('gain_category'),
      icon: Icons.bar_chart_rounded,
      iconColor: _kAmber,
      title: 'Gains par catégorie',
      kpis: [],
      chart: _BarChartWidget(points: f.gainByCategory, barColors: [_kGreen, _kPurple, _kRed, _kAmber]),
    );
  }
}

// ════════════════════════════════════════════════════════════
// COMPOSANTS RÉUTILISABLES
// ════════════════════════════════════════════════════════════

class _Section {
  final String id;
  final Widget widget;
  const _Section({required this.id, required this.widget});
}

class _KpiData {
  final String label;
  final String value;
  final double? trend; // null = pas de badge, positif = bon, négatif = mauvais
  final bool invertTrend; // pour les KPIs où une baisse est positive (ex: consommation)
  const _KpiData(this.label, this.value, this.trend, {this.invertTrend = false});
}

// ─── Card générique avec header + KPIs + graphe ──────────────
class _StatCard extends StatelessWidget {
  final String sectionId;
  final bool isFav;
  final VoidCallback onFavTap;
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<_KpiData> kpis;
  final Widget chart;
  final double chartHeight;
  final Widget? footer; // sous le graphique (texte d'analyse...)

  const _StatCard({
    required this.sectionId,
    required this.isFav,
    required this.onFavTap,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.kpis,
    required this.chart,
    this.chartHeight = 120,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color.fromARGB(50, 0, 0, 0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const Spacer(),
                GestureDetector(
                  onTap: onFavTap,
                  child: Icon(
                    isFav ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 20,
                    color: isFav ? _kAmber : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
            if (kpis.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kpis.map((k) => _buildKpi(k)).toList(),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(height: chartHeight, child: chart),
            if (footer != null) ...[
              const SizedBox(height: 12),
              footer!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildKpi(_KpiData k) {
    return Container(
      constraints: const BoxConstraints(minWidth: 100),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Color.fromARGB(100, 0, 0, 0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k.label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          const SizedBox(height: 3),
          Text(k.value,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600)),
          if (k.trend != null && k.trend!.isFinite) ...[
            const SizedBox(height: 2),
            _TrendBadge(trend: k.trend!, invert: k.invertTrend),
          ],
        ],
      ),
    );
  }
}

// ─── Badge tendance ──────────────────────────────────────────
class _TrendBadge extends StatelessWidget {
  final double trend; // positif = bon (vert), négatif = mauvais (rouge)
  final bool invert; // pour les KPIs où une baisse est positive (ex: consommation)
  const _TrendBadge({required this.trend, this.invert = false});

  @override
  Widget build(BuildContext context) {
    final isGood = invert ? trend <= 0 : trend >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isGood ? const Color(0xFFEAF3DE) : const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${isGood ? '↑' : '↓'} ${trend.abs().toStringAsFixed(1)}%',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isGood ? const Color(0xFF3B6D11) : const Color(0xFFA32D2D),
        ),
      ),
    );
  }
}

// ─── Covoiturage : gain moyen vs essence estimée, par nombre de passagers ────
class _CarpoolBarChart extends StatelessWidget {
  final List<CarpoolPassengerGroup> groups;
  const _CarpoolBarChart({required this.groups});

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const _NoDataWidget();

    return BarChart(BarChartData(
      barGroups: [
        for (int i = 0; i < groups.length; i++)
          BarChartGroupData(
            x: i,
            barsSpace: 4,
            barRods: [
              BarChartRodData(
                toY: groups[i].avgGain,
                color: _kGreen,
                width: 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
              if (groups[i].avgFuelCost != null)
                BarChartRodData(
                  toY: groups[i].avgFuelCost!,
                  color: _kRed,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
            ],
          ),
      ],
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 34,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i < 0 || i >= groups.length) return const SizedBox();
              final g = groups[i];
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${g.label} pass.\n${g.trips} trajet${g.trips > 1 ? 's' : ''}',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.grey.shade400)),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, _, rod, rodIndex) => BarTooltipItem(
            '${rodIndex == 0 ? 'Gain' : 'Essence'} : ${rod.toY.toStringAsFixed(1)} €',
            const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ),
    ));
  }
}

// ─── Covoiturage : légende et conclusion sous le graphique ───
class _CarpoolInsight extends StatelessWidget {
  final CarpoolSummary summary;
  const _CarpoolInsight({required this.summary});

  Widget _legend(Color color, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final net = s.net;
    final small = TextStyle(fontSize: 11, color: Colors.grey.shade500);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: 12, children: [
          _legend(_kGreen, 'Gain moyen par trajet'),
          _legend(_kRed, 'Essence estimée par trajet'),
        ]),
        const SizedBox(height: 8),
        if (net != null)
          Text(
            net >= 0
                ? 'Vos passagers vous ont versé ${net.toStringAsFixed(0)} € de plus que l\'essence estimée.'
                : 'L\'essence estimée a coûté ${(-net).toStringAsFixed(0)} € de plus que ce que vos passagers vous ont versé.',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: net >= 0 ? _kGreen : _kRed),
          )
        else
          Text('Coût de l\'essence inconnu : il faut au moins deux pleins complets avec kilométrage.', style: small),
        if (s.avgGainPerPassenger != null && s.avgCostPerTrip != null) ...[
          const SizedBox(height: 4),
          Text(
            'Un passager vous rapporte en moyenne ${s.avgGainPerPassenger!.toStringAsFixed(2)} € par trajet, '
            'pour ${s.avgCostPerTrip!.toStringAsFixed(2)} € d\'essence'
            '${s.avgCostPerKm == null ? '' : ' (${s.avgCostPerKm!.toStringAsFixed(3)} €/km)'}.'
            '${s.breakEvenPassengers == null ? '' : ' Il en faut ${s.breakEvenPassengers} pour couvrir l\'essence.'}',
            style: small,
          ),
        ],
        if (s.tripsWithoutCost > 0 && s.tripsWithCost > 0) ...[
          const SizedBox(height: 4),
          Text('${s.tripsWithoutCost} trajet(s) sans coût d\'essence connu ne sont pas comptés dans le solde.', style: small),
        ],
      ],
    );
  }
}

// ─── Graphe courbe simple (fl_chart) ─────────────────────────
class _LineChartWidget extends StatelessWidget {
  final List<ChartPoint> points;
  final Color lineColor;
  final String label;
  const _LineChartWidget(
      {required this.points, required this.lineColor, required this.label});

  @override
  Widget build(BuildContext context) {
    // Un mois sans donnée (consommation nulle) n'est pas tracé : la courbe relie les mois qui en ont, au lieu de
    // plonger à 0. L'axe garde tout de même toute la période, pour que les mois vides restent visibles.
    final spots = points
        .asMap()
        .entries
        .where((e) => e.value.value.isFinite && e.value.value > 0)
        .map((e) => FlSpot(e.key.toDouble(), (e.value.value * 100).roundToDouble() / 100))
        .toList();
    if (spots.isEmpty) return const _NoDataWidget();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: max(1, points.length - 1).toDouble(),
        minY: 0.0,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: _kBorder, strokeWidth: 0.5),
          drawVerticalLine: false,
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= points.length) return const SizedBox();
                final d = points[i].date;
                return Text('${d.month}/${d.year.toString().substring(2)}',
                    style: TextStyle(fontSize: 9, color: Colors.grey.shade400));
              },
              interval: 1,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: lineColor,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, i) => FlDotCirclePainter(
                radius: i == spots.length - 1 ? 4 : 0,
                color: lineColor,
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Graphe multi-courbes finances ───────────────────────────
class _MultiLineChartWidget extends StatelessWidget {
  final List<ChartPoint> expenses, gains, balance;
  const _MultiLineChartWidget(
      {required this.expenses, required this.gains, required this.balance});

  List<FlSpot> _toSpots(List<ChartPoint> pts) => pts
      .asMap()
      .entries
      .map((e) => FlSpot(e.key.toDouble(), e.value.value))
      .toList();

  @override
  Widget build(BuildContext context) {
    final maxLen = [expenses.length, gains.length, balance.length].reduce((a, b) => a > b ? a : b);
    if (maxLen < 2) return const _NoDataWidget();

    final pointInYear = gains.elementAt(0).date.difference(gains.elementAt(1).date).inDays > 32;


    return Column(
      children: [
        Expanded(
          child: LineChart(LineChartData(
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: _kBorder, strokeWidth: 0.5),
              drawVerticalLine: false,
            ),
            titlesData: FlTitlesData(
              leftTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:    AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= balance.length) return const SizedBox();
                  final d = balance[i].date;
                  return Text(
                    pointInYear
                    ? d.year.toString()
                    : '${d.month}/${d.year.toString().substring(2)}',
                      style: TextStyle(fontSize: 9, color: Colors.grey.shade400));
                },
                interval: 1.0,
              )),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              if (expenses.length >= 2) _bar(_toSpots(expenses), _kRed),
              if (gains.length >= 2)    _bar(_toSpots(gains),    _kGreen),
              if (balance.length >= 2)  _bar(_toSpots(balance),  _kPurple),
            ],
          )),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legend(_kRed,    'Dépenses'),
            const SizedBox(width: 12),
            _legend(_kGreen,  'Gains'),
            const SizedBox(width: 12),
            _legend(_kPurple, 'Solde'),
          ],
        ),
      ],
    );
  }

  LineChartBarData _bar(List<FlSpot> spots, Color c, {bool dashed = false}) =>
      LineChartBarData(
        spots: spots,
        isCurved: false,
        color: c,
        barWidth: dashed ? 1.5 : 2,
        dashArray: dashed ? [4, 3] : null,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(show: false),
      );
  
  Widget _legend(Color c, String label) => Row(
        children: [
          Container(width: 16, height: 2, color: c),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        ],
      );
}

// ─── Histogramme (fl_chart) ───────────────────────────────────
class _HistoBarChartWidget extends StatelessWidget {
  final List<ChartPoint> points;
  final Color barColor;
  const _HistoBarChartWidget({required this.points, required this.barColor});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const _NoDataWidget();
    final groups = points.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.value,
            color: barColor,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return BarChart(BarChartData(
      barGroups: groups,
      gridData: FlGridData(
        show: true,
        // getDrawingHorizontalLine: (_) =>
        //     FlLine(color: _kBorder, strokeWidth: 0.5),
        drawVerticalLine: false,
      ),
      titlesData: FlTitlesData(
        leftTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i < 0 || i >= points.length) return const SizedBox();
              final d = points[i].date;
              return Text('${d.month}/${d.year.toString().substring(2)}',
                  style: TextStyle(fontSize: 9, color: Colors.grey.shade400));
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, _, rod, __) => BarTooltipItem(
            '${rod.toY.toStringAsFixed(0)} km',
            const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ),
    ));
  }
}


// ─── classic barchart (fl_chart) ───────────────────────────────────
class _BarChartWidget extends StatelessWidget {
  final Map<String, double> points;
  final List<Color> barColors;
  const _BarChartWidget({required this.points, required this.barColors});

  static const _labels = {
    'fuel':  'Essence',
    'maintenance': 'Entretien',
    'carpooling':   'Covoiturage',
    'toll':    'Péage',
    'parking':  'Parking',
    'insurance': 'Assurance',
    'repair': 'Réparation',
    'fuel_allowance': 'Prime essence',
    'bonus': 'Bonus',
    'other':    'Autre',
  };

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const _NoDataWidget();

    final List<String> sortedKeys = points.keys.toList();
    sortedKeys.sort((a, b) => points[a]!.compareTo(points[b]!));

    final groups = sortedKeys.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: points[e.value]!,
            color: barColors[e.key % barColors.length],
            width: 24,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return BarChart(BarChartData(
      barGroups: groups,
      gridData: FlGridData(
        show: true,
        // getDrawingHorizontalLine: (_) =>
        //     FlLine(color: _kBorder, strokeWidth: 0.5),
        drawVerticalLine: false,
      ),
      titlesData: FlTitlesData(
        leftTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            getTitlesWidget: (v, _) {
              
              return Text(_labels[sortedKeys[v.toInt()]] ?? sortedKeys[v.toInt()],
                  style: TextStyle(fontSize: 9, color: Colors.grey.shade400));
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, _, rod, __) => BarTooltipItem(
            '${rod.toY.toStringAsFixed(0)} €',
            const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ),
    ));
  }
}


// ─── Camembert répartition (fl_chart) ────────────────────────
class _PieChartWidget extends StatelessWidget {
  final Map<String, double> data;
  const _PieChartWidget({required this.data});

  static const _labels = {
    'fuel':  'Essence',
    'maintenance': 'Entretien',
    'carpooling':   'Covoiturage',
    'toll':    'Péage',
    'parking':  'Parking',
    'insurance': 'Assurance',
    'repair': 'Réparation',
    'fuel_allowance': 'Prime essence',
    'bonus': 'Bonus',
    'other':    'Autre',
  };

  static const _colors = [
    Color(0xFF1D9E75), Color(0xFF534AB7), Color(0xFFD85A30),
    Color(0xFFEF9F27), Color(0xFFE24B4A), Color(0xFF378ADD), Color(0xFF888780),
  ];

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const _NoDataWidget();
    final total = data.values.fold(0.0, (s, v) => s + v);
    if (total == 0) return const _NoDataWidget();

    final entries = data.entries.toList();
    final sections = entries.asMap().entries.map((e) {
      final pct = e.value.value / total * 100;
      return PieChartSectionData(
        value: e.value.value,
        color: _colors[e.key % _colors.length],
        title: '${pct.toStringAsFixed(0)}%',
        radius: 40,
        titleStyle: const TextStyle(
            fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white),
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          child: PieChart(PieChartData(
            sections: sections,
            sectionsSpace: 2,
            centerSpaceRadius: 28,
          )),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: entries.asMap().entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: _colors[e.key % _colors.length],
                        shape: BoxShape.circle,
                      )),
                  const SizedBox(width: 5),
                  Text(
                    _labels[e.value.key] ?? e.value.key,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Placeholder pas de données ──────────────────────────────
class _NoDataWidget extends StatelessWidget {
  const _NoDataWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart_rounded, size: 28, color: Colors.grey.shade300),
          const SizedBox(height: 6),
          Text('Pas assez de données',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}