import 'package:car_manager/database.dart';
import 'package:car_manager/fuelAllowanceManager.dart';
import 'package:car_manager/pages/Expense/Details/fuelAllowance/fuelAllowanceList.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Fiche d'une prime essence : montant mensuel, période, arrêt / reprise et historique des versements.
class FuelAllowancePage extends StatefulWidget {
  const FuelAllowancePage({super.key, required this.car, this.allowanceId});

  final Car car;
  final int? allowanceId;

  @override
  State<FuelAllowancePage> createState() => _FuelAllowancePageState();
}

class _FuelAllowancePageState extends State<FuelAllowancePage> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  late final TextEditingController _labelController;
  late final TextEditingController _amountController;
  DateTime _startDate = DateUtils.dateOnly(DateTime.now());
  DateTime? _endDate;

  FuelAllowance? _allowance;
  List<FuelAllowanceTransaction> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
    _amountController = TextEditingController();
    _loadData();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// Charge la prime et son historique. [fillForm] : remplit aussi le formulaire (ouverture de la page) ;
  /// sinon seuls la date de fin et l'historique sont rechargés, pour ne pas perdre une saisie en cours
  /// après un arrêt / une reprise / un ajustement de versement.
  Future<void> _loadData({bool fillForm = true}) async {
    final id = widget.allowanceId;
    if (id == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final reader = context.read<CarProvider>().reader;
    final allowances = await reader.getCarFuelAllowances(widget.car.id);
    final allowance = allowances.where((a) => a.id == id).firstOrNull;
    final history = await reader.getFuelAllowanceHistory(id);
    if (!mounted) return;
    setState(() {
      _allowance = allowance;
      _history = history;
      if (allowance != null) {
        _endDate = allowance.lastPayment;
        if (fillForm) {
          _labelController.text = allowance.label;
          _amountController.text = _formatAmount(allowance.amount);
          _startDate = DateUtils.dateOnly(allowance.firstPayment);
        }
      }
      _loading = false;
    });
  }

  String _formatAmount(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  String? _validatePositiveAmount(String? value) {
    final parsed = _parseNumber(value ?? '');
    if (parsed == null) return 'Requis';
    if (parsed <= 0) return 'Doit être un nombre positif';
    return null;
  }

  DateTime _clampDate(DateTime date, DateTime min, DateTime max) {
    if (date.isBefore(min)) return min;
    if (date.isAfter(max)) return max;
    return date;
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = DateUtils.dateOnly(picked);
        // une fin antérieure au nouveau début n'a plus de sens
        if (_endDate != null && _endDate!.isBefore(_startDate)) _endDate = null;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final lastDate = DateTime(2100);
    final picked = await showDatePicker(
      context: context,
      initialDate: _clampDate(_endDate ?? DateTime.now(), _startDate, lastDate),
      firstDate: _startDate,
      lastDate: lastDate,
      helpText: 'Date du dernier versement',
    );
    if (picked != null) setState(() => _endDate = DateUtils.dateOnly(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final companion = FuelAllowancesCompanion(
      carId: Value(widget.car.id),
      label: Value(_labelController.text.trim()),
      amount: Value(_parseNumber(_amountController.text) ?? 0),
      firstPayment: Value(_startDate),
      lastPayment: Value(_endDate),
    );
    final provider = context.read<CarProvider>();
    if (_allowance != null) {
      await provider.updateFuelAllowance(_allowance!.id, companion);
    } else {
      await provider.addFuelAllowance(companion);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prime essence enregistrée')));
    Navigator.pop(context);
  }

  /// Arrête la prime à la date choisie (aujourd'hui par défaut) : plus de versement après.
  Future<void> _stop() async {
    final allowance = _allowance!;
    final first = DateUtils.dateOnly(allowance.firstPayment);
    final picked = await showDatePicker(
      context: context,
      initialDate: _clampDate(DateTime.now(), first, DateTime(2100)),
      firstDate: first,
      lastDate: DateTime(2100),
      helpText: 'Arrêter la prime : date du dernier versement',
      confirmText: 'Arrêter',
    );
    if (picked == null || !mounted) return;

    // arrêt à une date passée : les versements déjà générés après cette date n'ont plus lieu d'être
    final later = _history.where((t) => DateUtils.dateOnly(t.transaction.date).isAfter(DateUtils.dateOnly(picked))).length;
    var deleteLater = false;
    if (later > 0) {
      final choice = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Versements après cette date'),
          content: Text('$later versement${later > 1 ? 's' : ''} déjà généré${later > 1 ? 's' : ''} après le ${_dateFormat.format(picked)}. '
              'Les supprimer ?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler l\'arrêt')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Les conserver')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Les supprimer', style: TextStyle(color: Colors.red))),
          ],
        ),
      );
      if (choice == null || !mounted) return; // arrêt annulé
      deleteLater = choice;
    }

    await context.read<CarProvider>().stopFuelAllowance(allowance.id, picked, deleteLaterPayments: deleteLater);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prime arrêtée : dernier versement le ${_dateFormat.format(picked)}')));
    await _loadData(fillForm: false);
  }

  Future<void> _resume() async {
    await context.read<CarProvider>().resumeFuelAllowance(_allowance!.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prime reprise : les versements manquants ont été générés')));
    await _loadData(fillForm: false);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Supprimer cette prime essence et tous ses versements ? Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<CarProvider>().deleteFuelAllowance(_allowance!.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prime essence supprimée')));
    Navigator.pop(context);
  }

  /// Modifie le montant d'un versement ; peut aussi appliquer ce montant aux prochains versements.
  Future<void> _editTransaction(FuelAllowanceTransaction t) async {
    final result = await showDialog<({double amount, bool applyToFuture})>(
      context: context,
      builder: (ctx) => _EditPaymentDialog(
        date: _dateFormat.format(t.transaction.date),
        expectedAmount: t.allowance.expectedAmount,
        currentAmount: _formatAmount(t.transaction.price),
        parseNumber: _parseNumber,
      ),
    );

    if (result == null || !mounted) return;
    await context.read<CarProvider>().updateFuelAllowanceTransaction(t.transaction.id, result.amount, applyToFuture: result.applyToFuture);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result.applyToFuture
          ? 'Versement mis à jour. Prochains versements : ${result.amount.toStringAsFixed(2)} €'
          : 'Versement mis à jour : ${result.amount.toStringAsFixed(2)} €'),
    ));
    // le montant mensuel affiché doit suivre si on vient de le changer pour la suite
    await _loadData(fillForm: false);
    if (result.applyToFuture && _allowance != null && mounted) setState(() => _amountController.text = _formatAmount(_allowance!.amount));
  }

  Widget _badge(String text, Color background, Color foreground) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(4)),
        child: Text(text, style: TextStyle(fontSize: 11, color: foreground, fontWeight: FontWeight.bold)),
      );

  Widget _statusCard() {
    final allowance = _allowance!;
    final status = fuelAllowanceStatus(allowance, DateTime.now());
    final (text, color) = FuelAllowanceListPage.statusLabel(status);
    final ended = status == FuelAllowanceStatus.ended;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.circle, size: 12, color: color),
              const SizedBox(width: 8),
              Text(text, style: Theme.of(context).textTheme.titleSmall),
              if (allowance.lastPayment != null) Text(' · dernier versement le ${_dateFormat.format(allowance.lastPayment!)}'),
            ]),
            const SizedBox(height: 8),
            if (allowance.lastPayment == null || !ended)
              OutlinedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(allowance.lastPayment == null ? 'Arrêter la prime' : 'Changer la date d\'arrêt'),
              ),
            if (allowance.lastPayment != null) ...[
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: _resume,
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Reprendre la prime (supprimer la date de fin)'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _history.fold(0.0, (sum, t) => sum + t.transaction.price);

    return Scaffold(
      appBar: AppBar(title: Text(_allowance != null ? 'Prime essence' : 'Nouvelle prime essence')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    if (_allowance != null) ...[_statusCard(), const SizedBox(height: 16)],
                    TextFormField(
                      controller: _labelController,
                      decoration: const InputDecoration(labelText: 'Employeur ou intitulé (optionnel)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.business_outlined)),
                      maxLength: 32,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Montant mensuel',
                        helperText: 'S\'applique aux prochains versements. Les versements déjà générés ne changent pas : modifiez-les un par un dans l\'historique.',
                        helperMaxLines: 3,
                        border: OutlineInputBorder(),
                        suffixText: '€/mois',
                        prefixIcon: Icon(Icons.euro),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _validatePositiveAmount,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Premier versement'),
                      subtitle: Text('${_dateFormat.format(_startDate)} · versé ensuite le ${_startDate.day} de chaque mois'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectStartDate,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dernier versement (optionnel)'),
                      subtitle: Text(_endDate == null ? 'Pas de fin' : _dateFormat.format(_endDate!)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (_endDate != null)
                          IconButton(icon: const Icon(Icons.clear), tooltip: 'Supprimer la date de fin', onPressed: () => setState(() => _endDate = null)),
                        const Icon(Icons.calendar_today),
                      ]),
                      onTap: _selectEndDate,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _save, child: const Text('Enregistrer')),
                    if (_allowance != null) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _confirmDelete, child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
                    ],
                    if (_history.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      Text('Versements (${_history.length}) · total ${total.toStringAsFixed(2)} €', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final t in _history)
                        ListTile(
                          key: ValueKey('payment_${t.transaction.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.payments_outlined),
                          title: Row(children: [
                            Text('${t.transaction.price.toStringAsFixed(2)} €'),
                            if (t.transaction.price == 0) ...[const SizedBox(width: 8), _badge('Non versé', Colors.red.shade100, Colors.red)]
                            else if (t.isAdjusted) ...[const SizedBox(width: 8), _badge('Ajusté', Colors.orange.shade100, Colors.deepOrange)],
                          ]),
                          subtitle: Text(_dateFormat.format(t.transaction.date)),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            tooltip: 'Modifier ce versement',
                            onPressed: () => _editTransaction(t),
                          ),
                          onTap: () => _editTransaction(t),
                        ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

/// Boîte de dialogue de modification d'un versement. Elle possède son champ de saisie et le libère
/// elle-même : le libérer depuis l'écran appelant le détruirait pendant l'animation de fermeture.
class _EditPaymentDialog extends StatefulWidget {
  const _EditPaymentDialog({required this.date, required this.expectedAmount, required this.currentAmount, required this.parseNumber});

  final String date;
  final double expectedAmount;
  final String currentAmount;
  final double? Function(String) parseNumber;

  @override
  State<_EditPaymentDialog> createState() => _EditPaymentDialogState();
}

class _EditPaymentDialogState extends State<_EditPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(text: widget.currentAmount);
  bool _applyToFuture = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier le versement'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versement du ${widget.date}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text('Montant prévu : ${widget.expectedAmount.toStringAsFixed(2)} €', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Montant versé',
                helperText: '0 si rien n\'a été versé ce mois-là',
                border: OutlineInputBorder(),
                suffixText: '€',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = widget.parseNumber(value ?? '');
                if (parsed == null) return 'Requis';
                if (parsed < 0) return 'Doit être positif';
                return null;
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Appliquer ce montant aux prochains versements'),
              value: _applyToFuture,
              onChanged: (value) => setState(() => _applyToFuture = value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop((amount: widget.parseNumber(_controller.text)!, applyToFuture: _applyToFuture));
            }
          },
          child: const Text('Valider'),
        ),
      ],
    );
  }
}
