import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/widget/attachments_section.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class FuelPage extends StatefulWidget {
  const FuelPage({super.key, required this.car, this.transaction});

  // todo manage transac

  final Car car;
  
  final FuelTransaction? transaction;

  @override
  State<FuelPage> createState() => _FuelPageState();
}

class _FuelPageState extends State<FuelPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  late final TextEditingController _mileageController;
  late final TextEditingController _pricePerLiterController;
  late final TextEditingController _totalPriceController;
  
  final AttachmentDraft _attachments = AttachmentDraft();
  bool _isFullTank = false;
  bool _isSyncingFields = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final existingId = widget.transaction?.transaction.id;
    if (existingId != null) {
      context.read<CarProvider>().attachments.forTransaction(existingId).then((files) {
        if (mounted) _attachments.setExisting(files);
      });
    }

    
    _quantityController = TextEditingController(text: widget.transaction?.fuel.fuelAmount.toString() ?? '');
    _mileageController = TextEditingController(text: widget.transaction?.transaction.kilometers?.toString() ?? '');
    _totalPriceController = TextEditingController(text: widget.transaction?.transaction.price.toString() ?? '');
    _pricePerLiterController = TextEditingController(text: (widget.transaction != null && widget.transaction!.fuel.fuelAmount != 0) ? (widget.transaction!.transaction.price / widget.transaction!.fuel.fuelAmount).toString() : '');
    _isFullTank = widget.transaction?.fuel.tankFull ?? false;
    _selectedDate = widget.transaction?.transaction.date ?? DateTime.now();

    _quantityController.addListener(_handleQuantityChanged);
    _pricePerLiterController.addListener(_handlePricePerLiterChanged);
    _totalPriceController.addListener(_handleTotalPriceChanged);
  }

  @override
  void dispose() {
    _attachments.dispose();
    _quantityController.dispose();
    _mileageController.dispose();
    _pricePerLiterController.dispose();
    _totalPriceController.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  void _updateController(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }
    _isSyncingFields = true;
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
    _isSyncingFields = false;
  }

  void _handleQuantityChanged() {
    if (_isSyncingFields) {
      return;
    }
    final quantity = _parseNumber(_quantityController.text);
    final pricePerLiter = _parseNumber(_pricePerLiterController.text);
    if (quantity == null || pricePerLiter == null) {
      return;
    }
    _updateController(_totalPriceController, _formatNumber(quantity * pricePerLiter));
  }

  void _handlePricePerLiterChanged() {
    if (_isSyncingFields) {
      return;
    }
    final quantity = _parseNumber(_quantityController.text);
    final pricePerLiter = _parseNumber(_pricePerLiterController.text);
    if (quantity == null || pricePerLiter == null) {
      return;
    }
    _updateController(_totalPriceController, _formatNumber(quantity * pricePerLiter));
  }

  void _handleTotalPriceChanged() {
    if (_isSyncingFields) {
      return;
    }
    final quantity = _parseNumber(_quantityController.text);
    final totalPrice = _parseNumber(_totalPriceController.text);
    if (quantity == null || quantity == 0 || totalPrice == null) {
      return;
    }
    _updateController(_pricePerLiterController, _formatNumber(totalPrice / quantity));
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate == null) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );

    if (pickedTime == null) {
      setState(() {
        _selectedDate = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
      return;
    }

    setState(() {
      _selectedDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _saveFuel() async {
    if (_formKey.currentState!.validate()) {
        final transactionData = TransactionsCompanion(
          carId: Value(widget.car.id),
          date: Value(_selectedDate),
          price: Value(_parseNumber(_totalPriceController.text) ?? 0),
          category: Value('fuel'),
          kilometers: Value(int.tryParse(_mileageController.text)),
        );
        final fuelData = FuelHistoryCompanion(
          fuelAmount: Value(_parseNumber(_quantityController.text) ?? 0),
          tankFull: Value(_isFullTank),
          generated: Value(widget.transaction?.fuel.generated ?? false), // modifier un plein généré ne le rend pas « saisi à la main »
        );
        late final bool error;


        if (widget.transaction != null) {
          error = await context.read<CarProvider>().updateFuelEntry(
            widget.transaction!.transaction.id,
            transactionData,
            fuelData,
            attachmentDraft: _attachments
          );
        } else {
          error = await context.read<CarProvider>().addFuelEntry(widget.car.id, 
            transactionData,
            fuelData,
            attachmentDraft: _attachments
          );
        }
        if (!mounted) return;
        if (error) { 
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de l\'enregistrement : Incohérence détectée avec les entrées de transaction existantes')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Carburant enregistré')),
          );
          Navigator.pop(context);
        }
      return;
    }
  }

  String? _validatePositiveNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Requis';
    }
    final num? parsed = num.tryParse(value);
    if (parsed == null || parsed <= 0) {
      return 'Doit être un nombre positif';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter du carburant')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.transaction?.fuel.generated ?? false) ...[
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: const ListTile(
                    leading: Icon(Icons.auto_fix_high),
                    title: Text('Plein généré'),
                    subtitle: Text('Plein oublié ajouté par la régularisation : la quantité est une estimation d\'après la consommation moyenne d\'avant. Corrigez-la si vous la connaissez.'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _mileageController,
                decoration: const InputDecoration(
                  labelText: 'Kilométrage',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value == "" ? null : _validatePositiveNumber(value),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Réservoir rempli entièrement'),
                value: _isFullTank,
                onChanged: (value) => setState(() => _isFullTank = value ?? false),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantité approvisionnée',
                  border: const OutlineInputBorder(),
                  suffixText: ' L',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => _validatePositiveNumber(value),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pricePerLiterController,
                decoration: const InputDecoration(
                  labelText: 'Prix / Litre',
                  border: OutlineInputBorder(),
                  suffixText: ' €/L'
                ),
                keyboardType: TextInputType.number,
                validator: (value) => _validatePositiveNumber(value),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalPriceController,
                decoration: const InputDecoration(
                  labelText: 'Prix total',
                  border: OutlineInputBorder(),
                  suffixText: ' €'
                ),
                keyboardType: TextInputType.number,
                validator: (value) => _validatePositiveNumber(value),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Date et heure'),
                subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate)),
                onTap: () => _selectDateTime(context),
              ),
              const SizedBox(height: 16),
              AttachmentsSection(draft: _attachments, label: 'Ajouter un justificatif (ticket, facture...)'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveFuel,
                child: const Text('Enregistrer'),
              ),
              if (widget.transaction != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    bool confirm = false;
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirmer la suppression'),
                        content: const Text('Êtes-vous sûr de vouloir supprimer cette entrée de carburant ? Cette action est irréversible.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () async {
                              confirm = true;
                              Navigator.of(context).pop();
                            },
                            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ).then((_) async {
                      if (mounted && confirm) {
                        // ignore: use_build_context_synchronously
                        await context.read<CarProvider>().deleteTransaction(widget.transaction!.transaction.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Entrée de carburant supprimée')),
                        );
                        Navigator.pop(context); // close confirmation dialog
                      }
                    });
                  },
                  child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                ),
              ],
            ]
          ),
        ),
      ),
    );
  }
}