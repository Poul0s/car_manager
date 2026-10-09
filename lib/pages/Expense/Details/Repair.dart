import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/widget/attachments_section.dart';
import 'package:car_manager/widget/claim_info_card.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Une ligne de réparation en cours d'édition.
class _ItemRow {
  final TextEditingController label;
  final TextEditingController price;
  bool paid;

  _ItemRow({String label = '', String price = '', this.paid = false})
      : label = TextEditingController(text: label),
        price = TextEditingController(text: price);

  void dispose() {
    label.dispose();
    price.dispose();
  }
}

class RepairPage extends StatefulWidget {
  const RepairPage({super.key, required this.car, this.transaction});

  final Car car;
  final RepairTransaction? transaction;

  @override
  State<RepairPage> createState() => _RepairPageState();
}

class _RepairPageState extends State<RepairPage> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _mileageController;
  late final TextEditingController _totalController; // total saisi à la main quand il n'y a pas de lignes
  final List<_ItemRow> _items = [];
  final AttachmentDraft _attachments = AttachmentDraft();
  bool _hasQuote = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final repairTransaction = widget.transaction;
    _titleController = TextEditingController(text: repairTransaction?.repair.title ?? '');
    _descriptionController = TextEditingController(text: repairTransaction?.repair.description ?? '');
    _mileageController = TextEditingController(text: repairTransaction?.transaction.kilometers?.toString() ?? '');
    _totalController = TextEditingController(text: repairTransaction?.transaction.price.toString() ?? '');
    _hasQuote = repairTransaction?.repair.hasQuote ?? false;
    _selectedDate = repairTransaction?.transaction.date ?? DateTime.now();

    if (repairTransaction != null) {
      final provider = context.read<CarProvider>();
      final id = repairTransaction.transaction.id;
      provider.reader.getRepairItems(id).then((items) {
        if (!mounted) return;
        setState(() {
          _items.addAll(items.map((i) => _ItemRow(label: i.label, price: i.price.toString(), paid: i.paid)));
        });
      });
      provider.attachments.forTransaction(id).then((files) {
        if (mounted) _attachments.setExisting(files);
      });
    }
  }

  @override
  void dispose() {
    _attachments.dispose();
    for (final row in _items) {
      row.dispose();
    }
    _titleController.dispose();
    _descriptionController.dispose();
    _mileageController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  String? _validateAmount(String? value) {
    final parsed = _parseNumber(value ?? '');
    if (parsed == null) return 'Requis';
    if (parsed < 0) return 'Doit être positif';
    return null;
  }

  /// Sans devis, tout ce qui est saisi est déjà payé.
  bool _isPaid(_ItemRow row) => !_hasQuote || row.paid;

  double get _quotedTotal => _items.fold(0.0, (sum, row) => sum + (_parseNumber(row.price.text) ?? 0));
  double get _paidTotal => _items.where(_isPaid).fold(0.0, (sum, row) => sum + (_parseNumber(row.price.text) ?? 0));

  /// Montant réellement payé : somme des lignes payées s'il y en a, sinon le total saisi.
  double get _transactionPrice => _items.isEmpty ? (_parseNumber(_totalController.text) ?? 0) : _paidTotal;

  String _euro(double value) => '${value.toStringAsFixed(2)} €';

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(DateTime.now()) ? DateTime.now() : _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final transactionData = TransactionsCompanion(
      carId: Value(widget.car.id),
      date: Value(_selectedDate),
      price: Value(_transactionPrice),
      category: const Value('repair'),
      kilometers: Value(int.tryParse(_mileageController.text.trim())),
    );
    final repairData = RepairsCompanion(
      title: Value(_titleController.text.trim()),
      description: Value(_descriptionController.text.trim()),
      hasQuote: Value(_hasQuote),
    );
    final itemsData = _items
        .map((row) => RepairItemsCompanion(
              label: Value(row.label.text.trim()),
              price: Value(_parseNumber(row.price.text) ?? 0),
              paid: Value(_isPaid(row)),
            ))
        .toList();

    final provider = context.read<CarProvider>();
    final bool error;
    if (widget.transaction != null) {
      error = await provider.updateRepairEntry(widget.transaction!.transaction.id, transactionData, repairData, itemsData, attachmentDraft: _attachments);
    } else {
      error = await provider.addRepairEntry(widget.car.id, transactionData, repairData, itemsData, attachmentDraft: _attachments);
    }

    if (!mounted) return;
    if (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de l\'enregistrement : Incohérence détectée avec les entrées de transaction existantes')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réparation enregistrée')),
      );
      Navigator.pop(context);
    }
  }

  void _confirmDelete() {
    bool confirm = false;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette réparation, ses lignes et ses pièces jointes ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Réparation supprimée')),
        );
        Navigator.pop(context);
      }
    });
  }

  Widget _buildItemRow(int index) {
    final row = _items[index];
    return Padding(
      key: ObjectKey(row),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: TextFormField(
              controller: row.label,
              decoration: const InputDecoration(labelText: 'Poste', isDense: true),
              maxLength: 128,
              buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Requis' : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: row.price,
              decoration: const InputDecoration(labelText: 'Prix', suffixText: '€', isDense: true),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              validator: _validateAmount,
            ),
          ),
          if (_hasQuote)
            Column(
              children: [
                Checkbox(
                  value: row.paid,
                  visualDensity: VisualDensity.compact,
                  onChanged: (value) => setState(() => row.paid = value ?? false),
                ),
                const Text('Payé', style: TextStyle(fontSize: 11)),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Supprimer la ligne',
            onPressed: () => setState(() => _items.removeAt(index).dispose()),
          ),
        ],
      ),
    );
  }

  Widget _buildTotals(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final quoted = _quotedTotal;
    final paid = _paidTotal;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total des réparations : ${_euro(quoted)}', style: style),
          if (_hasQuote) ...[
            Text('Déjà payé : ${_euro(paid)}', style: style?.copyWith(color: Colors.green.shade600)),
            Text('Reste à payer : ${_euro(quoted - paid)}', style: style?.copyWith(color: quoted - paid > 0.005 ? Colors.deepOrange : null)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réparation')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              ClaimInfoCard(car: widget.car),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titre (ex. Accident parking, pare-chocs)', border: OutlineInputBorder()),
                maxLength: 64,
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description détaillée',
                  hintText: 'Circonstances, dégâts, tiers impliqué...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                keyboardType: TextInputType.multiline,
                minLines: 4,
                maxLines: 10,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date de l\'accident'),
                subtitle: Text(_dateFormat.format(_selectedDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              TextFormField(
                controller: _mileageController,
                decoration: const InputDecoration(labelText: 'Kilométrage (optionnel)'),
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || value.trim().isEmpty || int.tryParse(value.trim()) != null) ? null : 'Nombre entier attendu',
              ),
              const SizedBox(height: 16),
              AttachmentsSection(draft: _attachments, kind: AttachmentKind.photo),
              const Divider(height: 40),
              Text('Coût de la réparation', style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Un devis existe'),
                subtitle: const Text('Permet de marquer chaque ligne comme payée ou non'),
                value: _hasQuote,
                onChanged: (value) => setState(() => _hasQuote = value),
              ),
              for (int i = 0; i < _items.length; i++) _buildItemRow(i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _items.add(_ItemRow(paid: !_hasQuote))),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter une ligne'),
                ),
              ),
              if (_items.isEmpty)
                TextFormField(
                  controller: _totalController,
                  decoration: const InputDecoration(
                    labelText: 'Prix total',
                    helperText: 'Ou ajoutez des lignes pour détailler le coût',
                    border: OutlineInputBorder(),
                    suffixText: ' €',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _validateAmount,
                )
              else
                _buildTotals(context),
              const Divider(height: 40),
              AttachmentsSection(draft: _attachments, label: 'Ajouter d\'autres pièces jointes (devis, facture, constat rempli...)'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Enregistrer'),
              ),
              if (widget.transaction != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _confirmDelete,
                  child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
