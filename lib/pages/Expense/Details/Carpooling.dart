import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:car_manager/widget/place_autocomplete.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Saisie d'un covoiturage (gain) : trajet, distance, passagers, jour et gains totaux.
class CarpoolingPage extends StatefulWidget {
  const CarpoolingPage({super.key, required this.car, this.transaction});

  final Car car;
  final CarpoolTransaction? transaction;

  @override
  State<CarpoolingPage> createState() => _CarpoolingPageState();
}

class _CarpoolingPageState extends State<CarpoolingPage> {
  static const int _maxPassengers = 20;

  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  late final TextEditingController _departureController;
  late final TextEditingController _arrivalController;
  late final TextEditingController _distanceController;
  late final TextEditingController _gainController;
  int _passengers = 1;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  List<CarpoolRoute> _recentRoutes = [];
  List<String> _knownPlaces = [];

  @override
  void initState() {
    super.initState();
    final existing = widget.transaction;
    _departureController = TextEditingController(text: existing?.carpool.departure ?? '');
    _arrivalController = TextEditingController(text: existing?.carpool.arrival ?? '');
    _distanceController = TextEditingController(text: existing == null ? '' : _formatNumber(existing.carpool.distanceKm));
    _gainController = TextEditingController(text: existing == null ? '' : _formatNumber(existing.transaction.price));
    _passengers = existing?.carpool.passengers ?? 1;
    if (existing != null) _selectedDate = DateUtils.dateOnly(existing.transaction.date);
    _loadSuggestions();
  }

  @override
  void dispose() {
    _departureController.dispose();
    _arrivalController.dispose();
    _distanceController.dispose();
    _gainController.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    final reader = context.read<CarProvider>().reader;
    final routes = await reader.getRecentCarpoolRoutes();
    final places = await reader.getKnownCarpoolPlaces();
    if (!mounted) return;
    setState(() {
      _recentRoutes = routes;
      _knownPlaces = places;
    });
  }

  /// 12 plutôt que 12.0, mais 12.5 reste 12.5.
  String _formatNumber(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  String? _validateRequired(String? value) => (value == null || value.trim().isEmpty) ? 'Requis' : null;

  String? _validateDistance(String? value) {
    final parsed = _parseNumber(value ?? '');
    if (parsed == null) return 'Requis';
    if (parsed <= 0) return 'Doit être supérieure à 0';
    return null;
  }

  String? _validateGain(String? value) {
    final parsed = _parseNumber(value ?? '');
    if (parsed == null) return 'Requis';
    if (parsed < 0) return 'Doit être positif';
    return null;
  }

  /// Reprend un trajet déjà effectué : lieux, distance et nombre de passagers habituels.
  void _applyRoute(CarpoolRoute route) {
    setState(() {
      _departureController.text = route.departure;
      _arrivalController.text = route.arrival;
      _distanceController.text = _formatNumber(route.distanceKm);
      _passengers = route.passengers.clamp(1, _maxPassengers);
    });
  }

  /// Retour : le trajet inverse a la même distance.
  void _swapPlaces() {
    setState(() {
      final departure = _departureController.text;
      _departureController.text = _arrivalController.text;
      _arrivalController.text = departure;
    });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _selectedDate = DateUtils.dateOnly(date));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final transactionData = TransactionsCompanion(
      carId: Value(widget.car.id),
      date: Value(_selectedDate),
      price: Value(_parseNumber(_gainController.text) ?? 0),
      category: const Value('carpooling'),
    );
    final carpoolData = CarpoolingsCompanion(
      distanceKm: Value(_parseNumber(_distanceController.text) ?? 0),
      passengers: Value(_passengers),
      departure: Value(_departureController.text.trim()),
      arrival: Value(_arrivalController.text.trim()),
    );

    final provider = context.read<CarProvider>();
    if (widget.transaction != null) {
      await provider.updateCarpoolEntry(widget.transaction!.transaction.id, transactionData, carpoolData);
    } else {
      await provider.addCarpoolEntry(transactionData, carpoolData);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Covoiturage enregistré')));
    Navigator.pop(context);
  }

  void _confirmDelete() {
    bool confirm = false;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce covoiturage ? Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              confirm = true;
              Navigator.of(context).pop();
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ).then((_) async {
      if (mounted && confirm) {
        await context.read<CarProvider>().deleteTransaction(widget.transaction!.transaction.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Covoiturage supprimé')));
        Navigator.pop(context);
      }
    });
  }

  Widget _routeChip(CarpoolRoute route) {
    return ActionChip(
      avatar: const Icon(Icons.history, size: 16),
      label: Text('${route.departure} → ${route.arrival} · ${_formatNumber(route.distanceKm)} km'),
      onPressed: () => _applyRoute(route),
    );
  }

  Widget _passengersStepper() {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Passagers récupérés', border: OutlineInputBorder(), prefixIcon: Icon(Icons.people_alt_outlined)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: 'Un passager de moins',
            onPressed: _passengers > 1 ? () => setState(() => _passengers--) : null,
          ),
          Text('$_passengers', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Un passager de plus',
            onPressed: _passengers < _maxPassengers ? () => setState(() => _passengers++) : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gain = _parseNumber(_gainController.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Covoiturage')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (_recentRoutes.isNotEmpty) ...[
                Text('Trajets récents', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 4, children: [for (final route in _recentRoutes) _routeChip(route)]),
                const SizedBox(height: 16),
              ],
              PlaceAutocomplete(
                controller: _departureController,
                label: 'Point de départ',
                icon: Icons.trip_origin,
                places: _knownPlaces,
                validator: _validateRequired,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _swapPlaces,
                  icon: const Icon(Icons.swap_vert),
                  label: const Text('Inverser (retour)'),
                ),
              ),
              PlaceAutocomplete(
                controller: _arrivalController,
                label: 'Point d\'arrivée',
                icon: Icons.flag_outlined,
                places: _knownPlaces,
                validator: _validateRequired,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _distanceController,
                decoration: const InputDecoration(
                  labelText: 'Distance parcourue',
                  border: OutlineInputBorder(),
                  suffixText: 'km',
                  prefixIcon: Icon(Icons.route_outlined),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _validateDistance,
              ),
              const SizedBox(height: 16),
              _passengersStepper(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _gainController,
                decoration: InputDecoration(
                  labelText: 'Gains totaux',
                  helperText: gain != null && gain > 0 ? 'Soit ${(gain / _passengers).toStringAsFixed(2)} € par passager' : null,
                  border: const OutlineInputBorder(),
                  suffixText: '€',
                  prefixIcon: const Icon(Icons.euro),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                validator: _validateGain,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Jour du trajet'),
                subtitle: Text(_dateFormat.format(_selectedDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _submit, child: const Text('Enregistrer')),
              if (widget.transaction != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _confirmDelete, child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
