import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CarDetailPage extends StatefulWidget {
  const CarDetailPage({super.key, this.car});

  final Car? car;

  @override
  State<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends State<CarDetailPage> {
  late final TextEditingController _licenseController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _fuelCapacityController;
  late String? _selectedFuelType;
  final List<String> _fuelOptions = ['Essence', 'Diesel', 'Électrique', 'GPL', 'Autre']; // 'Hybride'

  @override
  void initState() {
    super.initState();
    _licenseController = TextEditingController(text: widget.car?.licensePlate ?? '');
    _brandController = TextEditingController(text: widget.car?.brand ?? '');
    _modelController = TextEditingController(text: widget.car?.model ?? '');
    _yearController = TextEditingController(text: widget.car?.year?.toString() ?? '');
    _fuelCapacityController = TextEditingController(text: widget.car?.fuelCapacity.toString() ?? '');
    _selectedFuelType = widget.car?.fuelType;
    if (_selectedFuelType != null && !_fuelOptions.contains(_selectedFuelType)) {
      _fuelOptions.add(_selectedFuelType!);
    }
  }

  @override
  void dispose() {
    _licenseController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _fuelCapacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.car == null;
    final title = isNew ? 'Ajouter un véhicule' : 'Véhicule ${widget.car!.licensePlate}';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _licenseController,
                decoration: const InputDecoration(labelText: 'Immatriculation*'),
                inputFormatters: [UpperCaseTextFormatter()], // set uppercase
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _brandController,
                decoration: const InputDecoration(labelText: 'Marque*'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _modelController,
                decoration: const InputDecoration(labelText: 'Modèle'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(labelText: 'Année'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fuelCapacityController,
                decoration: const InputDecoration(labelText: 'Capacité du réservoir*'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedFuelType != null && _selectedFuelType!.isNotEmpty ? _selectedFuelType : null,
                decoration: const InputDecoration(labelText: 'Type de carburant'),
                items: _fuelOptions
                    .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedFuelType = v),
              ),
              const SizedBox(height: 24),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  bool confirm = false;
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Confirmer'),
                      content: const Text('Êtes-vous sûr de vouloir annuler les modifications ?'),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Non'),
                        ),
                        TextButton(
                          onPressed: () {
                            confirm = true;
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Oui'),
                        ),
                      ],
                    ),
                  ).then((_) {
                    if (mounted && confirm) {
                      // ignore: use_build_context_synchronously
                      Navigator.pop(context);
                    }
                  });
                },
                child: const Text('Retour'),
              ),
            ),
            const SizedBox(width: 12),
            if (!isNew) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    bool confirm = false;
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Confirmer'),
                        content: const Text('Êtes-vous sûr de vouloir supprimer votre véhicule ? (Tout l\'historique du véhicule sera également supprimé)'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Non'),
                          ),
                          TextButton(
                            onPressed: () {
                              confirm = true;
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Oui'),
                          ),
                        ],
                      ),
                    ).then((_) {
                      if (mounted && confirm) {
                        context.read<CarProvider>().deleteCar(widget.car!.id);
                        // ignore: use_build_context_synchronously
                        Navigator.pop(context);
                      }
                    });
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Supprimer'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  if (_licenseController.text.trim().isEmpty || _brandController.text.trim().isEmpty || _fuelCapacityController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires.')),
                    );
                    return;
                  }
                  if (_fuelCapacityController.text.trim().isNotEmpty && (double.tryParse(_fuelCapacityController.text.trim()) == null || double.parse(_fuelCapacityController.text.trim()) <= 0)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('La capacité du réservoir doit être un nombre valide.')),
                    );
                    return;
                  }
                  if (_yearController.text.trim().isNotEmpty && (int.tryParse(_yearController.text.trim()) == null || int.parse(_yearController.text.trim()) <= 0)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('L\'année doit être un nombre entier valide.')),
                    );
                    return;
                  }

                  if (isNew) {
                    String fuelType = _selectedFuelType ?? _fuelOptions.last;
                    final newCar = CarsCompanion(
                      licensePlate: Value(_licenseController.text.trim()),
                      brand: Value(_brandController.text.trim()),
                      model: _modelController.text.trim().isEmpty ? Value.absent() : Value(_modelController.text.trim()),
                      year: _yearController.text.trim().isEmpty ? Value.absent() : Value(int.parse(_yearController.text.trim())),
                      fuelCapacity: Value(double.parse(_fuelCapacityController.text.trim())),
                      fuelType: Value(fuelType),
                    );
                    await context.read<CarProvider>().addCar(newCar);
                  } else {
                    // await update db
                    final updatedCar = widget.car!.copyWith(
                      licensePlate: _licenseController.text.trim(),
                      brand: _brandController.text.trim(),
                      model: _modelController.text.trim().isEmpty ? Value.absent() : Value(_modelController.text.trim()),
                      year: _yearController.text.trim().isEmpty ? Value.absent() : Value(int.parse(_yearController.text.trim())),
                      fuelCapacity: double.parse(_fuelCapacityController.text.trim()),
                      fuelType: _selectedFuelType ?? widget.car!.fuelType,
                    );
                    await context.read<CarProvider>().updateCar(updatedCar);
                  }
                  if (mounted) {
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(isNew ? 'Véhicule ajouté avec succès.' : 'Véhicule mis à jour avec succès.')),
                    );
                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                  }
                },
                child: const Text('Confirmer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}