import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/widget/attachments_section.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Saisie d'un bonus : n'importe quel gain ponctuel (prime, remboursement, vente...), décrit librement.
class BonusPage extends StatefulWidget {
  const BonusPage({super.key, required this.car, this.transaction});

  final Car car;
  final BonusTransaction? transaction;

  @override
  State<BonusPage> createState() => _BonusPageState();
}

class _BonusPageState extends State<BonusPage> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  final AttachmentDraft _attachments = AttachmentDraft();
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final existing = widget.transaction;
    _titleController = TextEditingController(text: existing?.bonus.title ?? '');
    _descriptionController = TextEditingController(text: existing?.bonus.description ?? '');
    _amountController = TextEditingController(text: existing == null ? '' : _formatAmount(existing.transaction.price));
    if (existing != null) {
      _selectedDate = DateUtils.dateOnly(existing.transaction.date);
      context.read<CarProvider>().attachments.forTransaction(existing.transaction.id).then((files) {
        if (mounted) _attachments.setExisting(files);
      });
    }
  }

  @override
  void dispose() {
    _attachments.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// 50 plutôt que 50.0, mais 12.5 reste 12.5.
  String _formatAmount(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  String? _validateAmount(String? value) {
    final parsed = _parseNumber(value ?? '');
    if (parsed == null) return 'Requis';
    if (parsed <= 0) return 'Doit être supérieur à 0';
    return null;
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
      price: Value(_parseNumber(_amountController.text) ?? 0),
      category: const Value('bonus'),
    );
    final bonusData = BonusesCompanion(
      title: Value(_titleController.text.trim()),
      description: Value(_descriptionController.text.trim()),
    );

    final provider = context.read<CarProvider>();
    if (widget.transaction != null) {
      await provider.updateBonusEntry(widget.transaction!.transaction.id, transactionData, bonusData, attachmentDraft: _attachments);
    } else {
      await provider.addBonusEntry(transactionData, bonusData, attachmentDraft: _attachments);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bonus enregistré')));
    Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce bonus et ses pièces jointes ? Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<CarProvider>().deleteTransaction(widget.transaction!.transaction.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bonus supprimé')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bonus')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Intitulé',
                  hintText: 'Prime de fin d\'année, remboursement, vente...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                ),
                maxLength: 64,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnelle)',
                  hintText: 'D\'où vient cet argent, détails...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 8,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Montant gagné',
                  border: OutlineInputBorder(),
                  suffixText: '€',
                  prefixIcon: Icon(Icons.euro),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _validateAmount,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date du gain'),
                subtitle: Text(_dateFormat.format(_selectedDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              AttachmentsSection(draft: _attachments, label: 'Ajouter un justificatif (fiche de paie, facture...)'),
              const SizedBox(height: 24),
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
