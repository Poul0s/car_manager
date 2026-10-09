import 'package:car_manager/database.dart';
import 'package:car_manager/notifications.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/attachment_service.dart';
import 'package:car_manager/services/claim_launcher.dart';
import 'package:car_manager/widget/attachments_section.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class InsurancePage extends StatefulWidget {
	const InsurancePage({super.key, required this.car, this.insuranceId});

	final Car car;
	final int? insuranceId;

	@override
	State<InsurancePage> createState() => _InsurancePageState();
}

class _InsurancePageState extends State<InsurancePage> {
	final _formKey = GlobalKey<FormState>();
	final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
	late final TextEditingController _insurerController;
	late final TextEditingController _claimUrlController;
	late final TextEditingController _claimNoteController;
	String? _claimAppPackage;
	String? _claimAppName;
	late final TextEditingController _monthlyPriceController;
	late final TextEditingController _renewalPriceController;

	static const List<String> _defaultInsuranceTypes = [
		'Tous risques',
		'Tiers',
		'Tiers+',
		'Tiers étendu',
		'Temporaire',
	];

	String? _selectedInsuranceType;
	DateTime _startDate = DateTime.now();
	DateTime? _endDate;
	final AttachmentDraft _attachments = AttachmentDraft();
	DateTime? _reminderDate;
	DateTime? _initialReminderDate; // rappel déjà enregistré (pour ne reprogrammer que s'il change)
	bool _isActive = true;

	InsuranceData? _insurance;
	List<InsuranceTransaction> _transactions = [];
	bool _loading = true;

	@override
	void initState() {
		super.initState();
		_insurerController = TextEditingController();
		_claimUrlController = TextEditingController();
		_claimNoteController = TextEditingController();
		_monthlyPriceController = TextEditingController();
		_renewalPriceController = TextEditingController();
		_loadData();
	}

	@override
	void dispose() {
		_attachments.dispose();
		_insurerController.dispose();
		_claimUrlController.dispose();
		_claimNoteController.dispose();
		_monthlyPriceController.dispose();
		_renewalPriceController.dispose();
		super.dispose();
	}

	String _computeAnnualTotal() {
		final monthly = _parseNumber(_monthlyPriceController.text);
		final renewal = _parseNumber(_renewalPriceController.text);
		if (monthly == null) return '—';
		final total = (monthly * 12) + (renewal ?? 0);
		return '${total.toStringAsFixed(2)} €/an';
	}

	Future<void> _loadData() async {
		if (mounted) {
			setState(() => _loading = true);
		}

		if (widget.insuranceId != null) {
			final carProvider = context.read<CarProvider>();
			final insurances = await carProvider.reader.getCarInsurances(widget.car.id);
			InsuranceData? insurance;
			try {
				insurance = insurances.firstWhere((i) => i.id == widget.insuranceId);
			} catch (_) {
				insurance = null;
			}

			final transactions = await carProvider.reader.getCarInsuranceHistory(widget.car.id, widget.insuranceId);
			final reminder = await carProvider.getInsuranceReminder(widget.insuranceId!);
			_attachments.setExisting(await carProvider.attachments.forInsurance(widget.insuranceId!));

			if (!mounted) return;
			setState(() {
				_insurance = insurance;
				_reminderDate = reminder;
				_initialReminderDate = reminder;
				_transactions = transactions;
				if (insurance != null) {
					_insurerController.text = insurance.company;
					_selectedInsuranceType = insurance.type;
					_claimUrlController.text = insurance.claimUrl ?? '';
					_claimNoteController.text = insurance.claimNote ?? '';
					_claimAppPackage = insurance.claimAppPackage;
					_claimAppName = insurance.claimAppName;
					_monthlyPriceController.text = insurance.price.toString();
					_renewalPriceController.text = insurance.renewalPrice?.toString() ?? '';
					_startDate = insurance.firstPayment;
					_endDate = insurance.lastPayment;
					_isActive = insurance.active;
				}
				_loading = false;
			});
		} else {
			if (!mounted) return;
			setState(() {
				_loading = false;
			});
		}
	}

	String _formatDate(DateTime? date) => date == null ? '—' : _dateFormat.format(date);

	double? _parseNumber(String value) {
		final normalized = value.trim().replaceAll(',', '.');
		if (normalized.isEmpty) {
			return null;
		}
		return double.tryParse(normalized);
	}

	Future<void> _selectStartDate(BuildContext context) async {
		final pickedDate = await showDatePicker(
			context: context,
			initialDate: _startDate,
			firstDate: DateTime(2000),
			lastDate: DateTime(2100),
		);
		if (pickedDate != null) {
			setState(() {
				_startDate = pickedDate;
				// une fin de contrat antérieure au nouveau début n'a plus de sens
				if (_endDate != null && _endDate!.isBefore(pickedDate)) {
					_endDate = null;
				}
			});
		}
	}

	/// Ramène [date] dans [min, max] : showDatePicker plante si initialDate est hors bornes.
	DateTime _clampDate(DateTime date, DateTime min, DateTime max) {
		if (date.isBefore(min)) return min;
		if (date.isAfter(max)) return max;
		return date;
	}

	Future<void> _selectEndDate(BuildContext context) async {
		final lastDate = DateTime(2100);
		final pickedDate = await showDatePicker(
			context: context,
			initialDate: _clampDate(_endDate ?? DateTime.now(), _startDate, lastDate),
			firstDate: _startDate,
			lastDate: DateTime(2100),
		);
		if (pickedDate != null) {
			setState(() {
				_endDate = pickedDate;
			});
		}
	}

	Future<void> _pickClaimApp() async {
		final messenger = ScaffoldMessenger.of(context);
		final List<InstalledApp> apps;
		try {
			apps = await ClaimLauncher.installedApps();
		} catch (_) {
			messenger.showSnackBar(const SnackBar(content: Text('Impossible de lister les applications installées')));
			return;
		}
		if (!mounted) return;

		final picked = await showDialog<InstalledApp>(
			context: context,
			builder: (ctx) {
				String query = '';
				return StatefulBuilder(
					builder: (ctx, setDialogState) {
						final filtered = apps.where((a) => a.name.toLowerCase().contains(query.toLowerCase())).toList();
						return AlertDialog(
							title: const Text('Application de déclaration'),
							content: SizedBox(
								width: double.maxFinite,
								height: 400,
								child: Column(
									children: [
										TextField(
											decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Rechercher'),
											onChanged: (value) => setDialogState(() => query = value),
										),
										Expanded(
											child: filtered.isEmpty
												? const Center(child: Text('Aucune application trouvée'))
												: ListView.builder(
													itemCount: filtered.length,
													itemBuilder: (_, i) => ListTile(
														title: Text(filtered[i].name),
														subtitle: Text(filtered[i].package, style: const TextStyle(fontSize: 11)),
														onTap: () => Navigator.of(ctx).pop(filtered[i]),
													),
												),
										),
									],
								),
							),
							actions: [
								TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
							],
						);
					},
				);
			},
		);
		if (picked != null) {
			setState(() {
				_claimAppPackage = picked.package;
				_claimAppName = picked.name;
			});
		}
	}

	Future<void> _saveInsurance() async {
		if (!_formKey.currentState!.validate()) {
			// un champ invalide peut être hors de l'écran : on dit pourquoi rien ne se passe
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text('Certains champs sont incomplets ou invalides : corrigez ceux marqués en rouge.')),
			);
			return;
		}

		if (_selectedInsuranceType == null || _selectedInsuranceType!.trim().isEmpty) {
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text('Veuillez sélectionner un type d\'assurance')),
			);
			return;
		}

		final insuranceData = InsuranceCompanion(
			carId: Value(widget.car.id),
			company: Value(_insurerController.text.trim()),
			type: Value(_selectedInsuranceType!.trim()),
			price: Value(_parseNumber(_monthlyPriceController.text) ?? 0),
			renewalPrice: Value(_parseNumber(_renewalPriceController.text)),
			firstPayment: Value(_startDate),
			lastPayment: Value(_endDate),
			active: Value(_isActive),
			claimUrl: Value(_claimUrlController.text.trim().isEmpty ? null : ClaimLauncher.parseWebUrl(_claimUrlController.text)?.toString()),
			claimNote: Value(_claimNoteController.text.trim().isEmpty ? null : _claimNoteController.text.trim()),
			claimAppPackage: Value(_claimAppPackage),
			claimAppName: Value(_claimAppName),
		);

		final carProvider = context.read<CarProvider>();

		final int insuranceId;
		try {
			if (_insurance != null) {
				insuranceId = _insurance!.id;
				await carProvider.updateInsurance(insuranceId, insuranceData, attachmentDraft: _attachments);
			} else {
				insuranceId = await carProvider.addInsurance(widget.car.id, insuranceData, attachmentDraft: _attachments);
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Enregistrement impossible : $e'), duration: const Duration(seconds: 12)),
				);
			}
			return;
		}

		// Rappel d'échéance : persisté et reprogrammé uniquement s'il a changé
		if (_reminderDate != _initialReminderDate) {
			await carProvider.setInsuranceReminder(insuranceId, _reminderDate);
			if (_reminderDate == null) {
				await cancelInsuranceReminder(insuranceId);
			} else {
				final car = widget.car;
				final message = 'Rappel : l\'assurance $_selectedInsuranceType chez ${_insurerController.text.trim()} '
					'pour votre ${car.brand} ${car.model ?? ''} (${car.licensePlate}) arrive à échéance'
					'${_endDate != null ? ' le ${_dateFormat.format(_endDate!)}' : ''}.';
				await scheduleInsuranceReminder(insuranceId, car.id, _reminderDate!, message);
			}
		}

		if (!mounted) return;
		ScaffoldMessenger.of(context).showSnackBar(
			const SnackBar(content: Text('Assurance enregistrée')),
		);
		Navigator.pop(context);
	}

	void _confirmDelete() {
		bool confirm = false;
		showDialog(
			context: context,
			builder: (context) => AlertDialog(
				title: const Text('Confirmer la suppression'),
				content: const Text(
					'Êtes-vous sûr de vouloir supprimer cette assurance et toutes ses transactions associées ? Cette action est irréversible.',
				),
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
				await cancelInsuranceReminder(_insurance!.id);
				if (!mounted) return;
				await context.read<CarProvider>().deleteInsurance(_insurance!.id);
				if (!mounted) return;
				ScaffoldMessenger.of(context).showSnackBar(
					const SnackBar(content: Text('Assurance supprimée')),
				);
				Navigator.pop(context);
			}
		});
	}

	String? _validateRequired(String? value) {
		if (value == null || value.trim().isEmpty) {
			return 'Requis';
		}
		return null;
	}

	String? _validatePositiveNumber(String? value) {
		if (value == null || value.trim().isEmpty) {
			return 'Requis';
		}
		final num? parsed = num.tryParse(value.trim().replaceAll(',', '.'));
		if (parsed == null || parsed <= 0) {
			return 'Doit être un nombre positif';
		}
		return null;
	}

	Future<void> _editTransactionPrice(InsuranceTransaction t) async {
		final controller = TextEditingController(text: t.transaction.price.toStringAsFixed(2));
		final formKey = GlobalKey<FormState>();

		final result = await showDialog<double>(
			context: context,
			builder: (ctx) => AlertDialog(
				title: const Text('Modifier le montant'),
				content: Form(
					key: formKey,
					child: Column(
						mainAxisSize: MainAxisSize.min,
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							Text(
								'Prélèvement du ${_dateFormat.format(t.transaction.date)}',
								style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
							),
							const SizedBox(height: 16),
							TextFormField(
								controller: controller,
								autofocus: true,
								decoration: const InputDecoration(
									labelText: 'Montant exceptionnel',
									border: OutlineInputBorder(),
									suffixText: '€',
								),
								keyboardType: const TextInputType.numberWithOptions(decimal: true),
								validator: _validatePositiveNumber,
							),
						],
					),
				),
				actions: [
					TextButton(
						onPressed: () => Navigator.of(ctx).pop(),
						child: const Text('Annuler'),
					),
					ElevatedButton(
						onPressed: () {
							if (formKey.currentState!.validate()) {
								final newPrice = _parseNumber(controller.text);
								Navigator.of(ctx).pop(newPrice);
							}
						},
						child: const Text('Valider'),
					),
				],
			),
		);

		if (result == null || !mounted) return;

		final carProvider = context.read<CarProvider>();
		await carProvider.updateTransactionPrice(t.transaction.id, result);
		final updatedTransactions = await carProvider.reader.getCarInsuranceHistory(widget.car.id, widget.insuranceId);
		if (!mounted) return;
		setState(() {
			_transactions = updatedTransactions;
		});
		ScaffoldMessenger.of(context).showSnackBar(
			SnackBar(content: Text('Montant mis à jour : ${result.toStringAsFixed(2)} €')),
		);
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: Text(_insurance != null ? 'Modifier l\'assurance' : 'Nouvelle assurance'),
			),
			body: _loading
			? const Center(child: CircularProgressIndicator())
			: Padding(
				padding: const EdgeInsets.all(16),
				child: Form(
					key: _formKey,
					child: ListView(
						children: [
							TextFormField(
								controller: _insurerController,
								decoration: const InputDecoration(
									labelText: 'Assureur',
									border: OutlineInputBorder(),
								),
								keyboardType: TextInputType.text,
								inputFormatters: [LengthLimitingTextInputFormatter(32)],
								validator: _validateRequired,
							),
							const SizedBox(height: 16),
							DropdownButtonFormField<String>(
								initialValue: _selectedInsuranceType != null && _defaultInsuranceTypes.contains(_selectedInsuranceType)
									? _selectedInsuranceType
									: null,
								decoration: const InputDecoration(
									labelText: 'Type d\'Assurance',
									border: OutlineInputBorder(),
								),
								items: _defaultInsuranceTypes.map((type) => DropdownMenuItem(
									value: type,
									child: Text(type),
								)).toList(),
								onChanged: (value) => setState(() => _selectedInsuranceType = value),
								validator: (value) => value == null || value.isEmpty ? 'Requis' : null,
							),
							const SizedBox(height: 16),
							TextFormField(
								controller: _monthlyPriceController,
								decoration: const InputDecoration(
									labelText: 'Prix mensuel',
									border: OutlineInputBorder(),
									suffixText: '€/mois',
								),
								keyboardType: const TextInputType.numberWithOptions(decimal: true),
								validator: _validatePositiveNumber,
							),
							const SizedBox(height: 16),
							TextFormField(
								controller: _renewalPriceController,
								decoration: const InputDecoration(
									labelText: 'Surcoût de renouvellement annuel',
									hintText: 'Somme supplémentaire au renouvellement',
									border: OutlineInputBorder(),
									suffixText: '€/an',
								),
								keyboardType: const TextInputType.numberWithOptions(decimal: true),
								onChanged: (_) => setState(() {}),
							),
							const SizedBox(height: 8),
							Padding(
								padding: const EdgeInsets.symmetric(horizontal: 4),
								child: Text(
									'Coût annuel total estimé : ${_computeAnnualTotal()}',
									style: Theme.of(context).textTheme.bodyMedium?.copyWith(
										color: Theme.of(context).colorScheme.primary,
										fontWeight: FontWeight.w600,
									),
								),
							),
							const SizedBox(height: 16),
							SwitchListTile(
								title: const Text('Assurance active'),
								subtitle: Text(_isActive ? 'Les transactions mensuelles seront générées automatiquement' : 'Contrat terminé'),
								value: _isActive,
								onChanged: (value) => setState(() => _isActive = value),
							),
							const SizedBox(height: 16),
							ListTile(
								title: const Text('Date de début de contrat'),
								subtitle: Text(_formatDate(_startDate)),
								trailing: const Icon(Icons.calendar_today),
								onTap: () => _selectStartDate(context),
							),
							const SizedBox(height: 16),
							ListTile(
								title: const Text('Date de fin de contrat'),
								subtitle: Text(_formatDate(_endDate)),
								trailing: Row(
									mainAxisSize: MainAxisSize.min,
									children: [
										if (_endDate != null)
											IconButton(
												icon: const Icon(Icons.clear),
												onPressed: () => setState(() => _endDate = null),
											),
										const Icon(Icons.calendar_today),
									],
								),
								onTap: () => _selectEndDate(context),
							),
							const SizedBox(height: 16),
							ElevatedButton.icon(
								onPressed: () async {
									final today = DateUtils.dateOnly(DateTime.now());
									final lastDate = DateTime(2100);
									final date = await showDatePicker(
										context: context,
										initialDate: _clampDate(_reminderDate ?? _endDate ?? today.add(const Duration(days: 30)), today, lastDate),
										firstDate: today,
										lastDate: lastDate,
									);
									if (date != null) {
										setState(() => _reminderDate = date);
									}
								},
								icon: const Icon(Icons.notifications_active),
								label: Text(_reminderDate == null
									? 'Rappel d\'échéance (optionnel)'
									: 'Rappel le ${_dateFormat.format(_reminderDate!)}'),
							),
							if (_reminderDate != null)
								Align(
									alignment: Alignment.centerRight,
									child: TextButton(
										onPressed: () => setState(() => _reminderDate = null),
										child: const Text('Supprimer le rappel', style: TextStyle(color: Colors.red)),
									),
								),
							const SizedBox(height: 16),
							AttachmentsSection(draft: _attachments, label: 'Ajouter des documents (contrat, attestation...)'),
							const SizedBox(height: 24),
							Text('Déclaration de sinistre (constat)', style: Theme.of(context).textTheme.titleMedium),
							const SizedBox(height: 4),
							Text(
								'Renseignez ce que vous voulez : ces moyens seront proposés quand vous enregistrez une réparation.',
								style: Theme.of(context).textTheme.bodySmall,
							),
							const SizedBox(height: 12),
							TextFormField(
								controller: _claimUrlController,
								decoration: const InputDecoration(
									labelText: 'Lien de déclaration en ligne',
									hintText: 'https://...',
									border: OutlineInputBorder(),
									prefixIcon: Icon(Icons.link),
								),
								keyboardType: TextInputType.url,
								validator: (value) => (value == null || value.trim().isEmpty || ClaimLauncher.parseWebUrl(value) != null)
									? null
									: 'Adresse web invalide',
							),
							const SizedBox(height: 16),
							TextFormField(
								controller: _claimNoteController,
								decoration: const InputDecoration(
									labelText: 'Indication',
									hintText: 'Numéro à appeler, marche à suivre...',
									border: OutlineInputBorder(),
									prefixIcon: Icon(Icons.info_outline),
								),
								keyboardType: TextInputType.multiline,
								minLines: 1,
								maxLines: 4,
							),
							if (ClaimLauncher.appsSupported) ...[
								const SizedBox(height: 8),
								ListTile(
									contentPadding: EdgeInsets.zero,
									leading: const Icon(Icons.apps),
									title: const Text('Application de déclaration'),
									subtitle: Text(_claimAppName ?? 'Aucune'),
									trailing: _claimAppPackage == null
										? const Icon(Icons.chevron_right)
										: IconButton(
											icon: const Icon(Icons.clear),
											tooltip: 'Retirer',
											onPressed: () => setState(() {
												_claimAppPackage = null;
												_claimAppName = null;
											}),
										),
									onTap: _pickClaimApp,
								),
							],
							const SizedBox(height: 8),
							AttachmentsSection(draft: _attachments, kind: AttachmentKind.claim, label: 'Ajouter le constat (PDF à remplir)'),
							const SizedBox(height: 24),
							ElevatedButton(
								onPressed: _saveInsurance,
								child: const Text('Enregistrer'),
							),
							if (_insurance != null) ...[
								const SizedBox(height: 16),
								ElevatedButton(
									onPressed: _confirmDelete,
									child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
								),
							],
							if (_transactions.isNotEmpty) ...[
								const SizedBox(height: 32),
								Text(
									'Historique des paiements (${_transactions.length})',
									style: Theme.of(context).textTheme.titleMedium,
								),
								const SizedBox(height: 8),
								..._transactions.map((t) {
									final insurance = _insurance;
									final bool isAnniversary = insurance != null &&
										t.transaction.date.month == insurance.firstPayment.month &&
										t.transaction.date.year > insurance.firstPayment.year;
									final double expectedPrice = (insurance != null)
										? (insurance.price + (isAnniversary && insurance.renewalPrice != null ? insurance.renewalPrice! : 0))
										: t.transaction.price;
									final bool isCustomPrice = (t.transaction.price - expectedPrice).abs() > 0.01;

									return ListTile(
										leading: const Icon(Icons.payment),
										title: Row(
											children: [
												Text('${t.transaction.price.toStringAsFixed(2)} €'),
												if (isCustomPrice) ...[
													const SizedBox(width: 8),
													Container(
														padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
														decoration: BoxDecoration(
															color: Colors.orange.shade100,
															borderRadius: BorderRadius.circular(4),
														),
														child: const Text(
															'Ajusté',
															style: TextStyle(fontSize: 11, color: Colors.deepOrange, fontWeight: FontWeight.bold),
														),
													),
												] else if (isAnniversary && insurance.renewalPrice != null && insurance.renewalPrice! > 0) ...[
													const SizedBox(width: 8),
													Container(
														padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
														decoration: BoxDecoration(
															color: Colors.blue.shade100,
															borderRadius: BorderRadius.circular(4),
														),
														child: const Text(
															'Renouvellement',
															style: TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold),
														),
													),
												],
											],
										),
										subtitle: Text(_dateFormat.format(t.transaction.date)),
										trailing: IconButton(
											icon: const Icon(Icons.edit_outlined, size: 20),
											tooltip: 'Modifier ce montant',
											onPressed: () => _editTransactionPrice(t),
										),
										onTap: () => _editTransactionPrice(t),
									);
								}),
							],
						],
					),
				),
			),
		);
	}
}
