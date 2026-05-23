import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key, required this.car, TransactionWithDetails? transaction});

  final Car car;

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  final _formKey = GlobalKey<FormState>();
  final _mileageController = TextEditingController();
  final _priceController = TextEditingController();
  final _repairTypeController = TextEditingController();
  final _nextMileageController = TextEditingController();
  DateTime? _nextReminderDate;
  List<String> _attachedFiles = [];
  List<MaintenanceTransaction> _transactionHistory = [];
  bool _isSyncingMaintenance = false;
  DateTime _selectedDate = DateTime.now();

  final List<String> _defaultRepairTypes = [
    'Vidange',
    'Freins',
    'batterie',
    'Filtre à air',
    'Pneus'
  ];
  // todo add from history

  @override
  void dispose() {
    _mileageController.dispose();
    _priceController.dispose();
    _repairTypeController.dispose();
    _nextMileageController.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final kilometer = int.tryParse(_mileageController.text);
      int? nextReminderKm;
      int? reminderInKm = int.tryParse(_nextMileageController.text);
      if (kilometer != null && reminderInKm != null) {
        nextReminderKm = reminderInKm + kilometer;
      }
      final error = await context.read<CarProvider>().addMaintenanceEntry(widget.car.id, 
          TransactionsCompanion(
            carId: Value(widget.car.id),
            date: Value(_selectedDate),
            price: Value(_parseNumber(_priceController.text) ?? 0),
            category: Value('maintenance'),
            kilometers: Value(kilometer),
          ),
          MaintenancesCompanion(
            type: Value(_repairTypeController.text.trim()),
            nextReminderDate: Value(_nextReminderDate),
            nextReminderMileage: Value(nextReminderKm),
          )
        );
        if (!mounted) return;
        if (error) { 
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de l\'enregistrement : Incohérence détectée avec les entrées de transaction existantes')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entretien enregistré')),
          );
          Navigator.pop(context);
        }
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    getTransactions();
    _repairTypeController.addListener(_checkPreviousMaintenance);
  }

  void _checkPreviousMaintenance() {
    final type = _repairTypeController.text.trim().toLowerCase();
    // todo trims
    if (_nextReminderDate != null && _nextMileageController.text.isNotEmpty || _isSyncingMaintenance) {
      return;
    }
    _isSyncingMaintenance = true;
    try {
      late final MaintenanceTransaction? lastSameType;
      try {
        lastSameType = _transactionHistory.firstWhere((t) => t.maintenance.type.toLowerCase() == type);
      } catch (e) {
        lastSameType = null;
      }
      if (lastSameType != null) {
        if (lastSameType.maintenance.nextReminderDate != null && _nextReminderDate == null) {
          final lastDate = lastSameType.transaction.date;
          final nextReminderDate = lastSameType.maintenance.nextReminderDate!;
          final dateDiff = nextReminderDate.difference(lastDate);
          setState(() => _nextReminderDate = DateTime.now().add(dateDiff));
        }
        if (lastSameType.maintenance.nextReminderMileage != null && _nextMileageController.text.isEmpty) {
          final lastMileage = lastSameType.transaction.kilometers!;
          final nextReminderMileage = lastSameType.maintenance.nextReminderMileage!;
          final mileageDiff = nextReminderMileage - lastMileage;
          setState(() => _nextMileageController.text = mileageDiff.toString());
        }
      }
    } catch (_) {
      return;
    }
    _isSyncingMaintenance = false;
  }

  Future<void> getTransactions() async {
    final lst = await context.read<CarProvider>().getCarMaintenanceHistory(widget.car.id, null);
    setState(() {
      _transactionHistory = lst;
      _checkPreviousMaintenance();
    });
  }


  @override
  Widget build(BuildContext context) {
    final repairsTypesFromHistory = (_transactionHistory.map((t) => t.maintenance.type).toList() + _defaultRepairTypes).toSet().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Entretien')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _mileageController,
                decoration: const InputDecoration(labelText: 'Kilométrage'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Requis' : null,
              ),
              const SizedBox(height: 16),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  return repairsTypesFromHistory
                      .where((type) => type
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase()))
                      .toList();
                },
                onSelected: (String selection) {
                  _repairTypeController.text = selection;
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  _repairTypeController.addListener(() {
                    controller.text = _repairTypeController.text;
                  });
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(labelText: 'Type de réparation'),
                    onChanged: (value) => _repairTypeController.text = value,
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Requis' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Prix',
                  border: OutlineInputBorder(),
                  suffixText: ' €'
                  ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Requis' : null, // todo _validatePositiveNumber
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    setState(() => _nextReminderDate = date);
                  }
                },
                child: Text(_nextReminderDate == null
                    ? 'Prochaine date de rappel (optionnel)'
                    : DateFormat('dd/MM/yyyy').format(_nextReminderDate!)),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nextMileageController,
                decoration: const InputDecoration(
                    labelText: 'Rappel dans X km (optionnel)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // todo Handle file picker
                  setState(() => _attachedFiles.add('File'));
                },
                icon: const Icon(Icons.attach_file),
                label: const Text('Attacher des fichiers (optionnel)'),
              ),
              if (_attachedFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Fichiers: ${_attachedFiles.length} attachés'),
                ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Date et heure'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}