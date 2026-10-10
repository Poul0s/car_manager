import 'dart:io';

import 'package:car_manager/pages/Backup/DriveConsentDialog.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/backup/backup_destination.dart';
import 'package:car_manager/services/backup/backup_scheduler.dart';
import 'package:car_manager/services/backup/backup_service.dart';
import 'package:car_manager/services/backup/backup_settings.dart';
import 'package:car_manager/services/backup/drive_destination.dart';
import 'package:car_manager/services/backup/folder_destination.dart';
import 'package:car_manager/services/export_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Sauvegarde automatique (Google Drive ou dossier au choix) et restauration.
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  final DateFormat _secondsFormat = DateFormat('dd/MM/yyyy HH:mm:ss'); // deux sauvegardes d'une même minute restent distinguables

  BackupSettings? _settings;
  String? _busyLabel; // non null : une opération est en cours
  List<BackupEntry>? _entries;
  String? _entriesError;
  bool _showEntries = false;

  CarProvider get _provider => context.read<CarProvider>();

  @override
  void initState() {
    super.initState();
    _reloadSettings();
  }

  Future<void> _reloadSettings() async {
    final settings = await _provider.backup.loadSettings();
    if (mounted) setState(() => _settings = settings);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<T?> _busy<T>(String label, Future<T> Function() action) async {
    setState(() => _busyLabel = label);
    try {
      return await action();
    } finally {
      if (mounted) setState(() => _busyLabel = null);
    }
  }

  // ─── destination ───────────────────────────────────────────────

  Future<void> _selectDestination(BackupDestinationType type) async {
    final settings = _settings!;
    if (type == settings.destination) return;

    String? folderUri;
    String? folderName;
    String? driveAccount;

    if (type == BackupDestinationType.folder) {
      final picked = await FolderBackupDestination.pick();
      if (picked == null) return;
      folderUri = picked.uri;
      folderName = picked.name;
    } else if (type == BackupDestinationType.drive) {
      if (!await showDriveConsentDialog(context)) return; // information préalable : l'utilisateur doit savoir ce qui part chez Google
      if (!mounted) return;
      try {
        final token = await _busy('Connexion à Google...', () => DriveAuth.accessToken(interactive: true));
        if (token == null) {
          _snack('Connexion Google impossible');
          return;
        }
        driveAccount = await _busy<String?>('Connexion à Google...', () => DriveBackupDestination(DriveAuth.accessToken).accountEmail());
      } on BackupException catch (e) {
        _snack(e.message);
        return;
      }
    }

    settings
      ..destination = type
      ..folderUri = folderUri ?? settings.folderUri
      ..folderName = folderName ?? settings.folderName
      ..driveAccount = driveAccount ?? settings.driveAccount;
    if (type == BackupDestinationType.none) settings.frequency = BackupFrequency.off;
    await settings.saveConfig();

    // nouvelle destination : aucune sauvegarde n'y existe encore
    settings
      ..lastSuccess = null
      ..lastFingerprint = null
      ..lastError = null;
    await settings.saveStatus();

    _entries = null;
    await BackupScheduler.apply(settings);
    if (!mounted) return;
    setState(() {});

    if (type != BackupDestinationType.none && settings.frequency == BackupFrequency.off) {
      await _askFrequency();
    }
  }

  /// Demande la fréquence de sauvegarde automatique ; une fois choisie, fait une première sauvegarde.
  Future<void> _askFrequency() async {
    final choice = await showDialog<BackupFrequency>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Fréquence de la sauvegarde automatique'),
        children: [
          for (final frequency in BackupFrequency.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(frequency),
              child: Row(
                children: [
                  Expanded(child: Text(frequency.label)),
                  if (frequency == BackupFrequency.weekly) Text('conseillé', style: Theme.of(ctx).textTheme.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    await _setFrequency(choice);
    if (choice != BackupFrequency.off && mounted) await _backupNow(force: true);
  }

  Future<void> _setFrequency(BackupFrequency frequency) async {
    final settings = _settings!;
    settings.frequency = frequency;
    await settings.saveConfig();
    await BackupScheduler.apply(settings);
    if (mounted) setState(() {});
  }

  Future<void> _signOutDrive() async {
    await DriveAuth.signOut();
    final settings = _settings!;
    settings
      ..destination = BackupDestinationType.none
      ..frequency = BackupFrequency.off
      ..driveAccount = null
      ..lastSuccess = null
      ..lastFingerprint = null
      ..lastError = null;
    await settings.saveConfig();
    await settings.saveStatus();
    await BackupScheduler.apply(settings);
    _entries = null;
    if (mounted) setState(() {});
  }

  // ─── sauvegarde / restauration ─────────────────────────────────

  Future<void> _backupNow({bool force = true}) async {
    final result = await _busy('Sauvegarde en cours...', () => _provider.backup.runBackup(force: force));
    await _reloadSettings();
    if (!mounted || result == null) return;
    switch (result.outcome) {
      case BackupOutcome.uploaded:
        _snack('Sauvegarde terminée');
      case BackupOutcome.unchanged:
        _snack('Rien n\'a changé depuis la dernière sauvegarde');
      case BackupOutcome.notConfigured:
        _snack('Choisissez d\'abord une destination');
      case BackupOutcome.authRequired:
      case BackupOutcome.failed:
        _snack('Sauvegarde impossible : ${result.message ?? 'erreur inconnue'}');
    }
    if (_showEntries) await _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() {
      _entriesError = null;
    });
    try {
      final entries = await _provider.backup.list();
      if (mounted) setState(() => _entries = entries);
    } on BackupException catch (e) {
      if (mounted) setState(() => _entriesError = e.message);
    } catch (e) {
      if (mounted) setState(() => _entriesError = 'Impossible de lire les sauvegardes : $e');
    }
  }

  Future<void> _toggleEntries() async {
    setState(() => _showEntries = !_showEntries);
    if (_showEntries) await _loadEntries();
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(action, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    return ok ?? false;
  }

  String _summary(ImportResult result) {
    final skipped = result.skippedAttachments > 0 ? ' (${result.skippedAttachments} ignorée(s))' : '';
    return '${result.cars} voiture(s), ${result.transactions} transaction(s), ${result.attachments} pièce(s) jointe(s)$skipped';
  }

  Future<void> _restoreEntry(BackupEntry entry) async {
    final confirmed = await _confirm(
      'Restaurer cette sauvegarde ?',
      'Toutes vos données actuelles (voitures, dépenses, assurances, pièces jointes) seront REMPLACÉES par celles de la sauvegarde du '
          '${_dateFormat.format(entry.createdAt)}. Cette action est irréversible.',
      'Remplacer',
    );
    if (!confirmed || !mounted) return;
    try {
      final result = await _busy('Restauration en cours...', () => _provider.restoreFromBackup(entry));
      if (mounted && result != null) _snack('Restauration terminée : ${_summary(result)}');
    } on BackupException catch (e) {
      if (mounted) _snack('Restauration impossible : ${e.message}');
    } catch (_) {
      if (mounted) _snack('Restauration impossible : sauvegarde invalide ou corrompue. Vos données n\'ont pas été modifiées.');
    }
  }

  Future<void> _deleteEntry(BackupEntry entry) async {
    final confirmed = await _confirm('Supprimer cette sauvegarde ?', 'La sauvegarde du ${_dateFormat.format(entry.createdAt)} sera supprimée.', 'Supprimer');
    if (!confirmed || !mounted) return;
    try {
      await _busy('Suppression...', () => _provider.backup.delete(entry));
      await _loadEntries();
    } on BackupException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Future<void> _restoreFromFile() async {
    final confirmed = await _confirm(
      'Restaurer depuis un fichier ?',
      'Toutes vos données actuelles (voitures, dépenses, assurances, pièces jointes) seront REMPLACÉES par le contenu du fichier choisi. '
          'Cette action est irréversible.',
      'Choisir le fichier',
    );
    if (!confirmed || !mounted) return;
    try {
      final result = await _busy('Restauration en cours...', () => _provider.restoreFromFile());
      if (mounted && result != null) _snack('Restauration terminée : ${_summary(result)}');
    } catch (_) {
      if (mounted) _snack('Restauration impossible : fichier invalide ou corrompu. Vos données n\'ont pas été modifiées.');
    }
  }

  // ─── interface ─────────────────────────────────────────────────

  Widget _destinationTile({required BackupDestinationType type, required IconData icon, required String title, required String subtitle, bool enabled = true}) {
    final selected = _settings!.destination == type;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent, width: 2),
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: selected ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
        enabled: enabled && _busyLabel == null,
        onTap: () => _selectDestination(type),
      ),
    );
  }

  Widget _statusCard() {
    final settings = _settings!;
    final hasError = settings.lastError != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(hasError ? Icons.error_outline : Icons.cloud_done_outlined, color: hasError ? Colors.red : Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    settings.lastSuccess == null ? 'Aucune sauvegarde effectuée' : 'Dernière sauvegarde : ${_dateFormat.format(settings.lastSuccess!)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            if (hasError) ...[
              const SizedBox(height: 6),
              Text(
                'Dernière tentative${settings.lastAttempt == null ? '' : ' (${_dateFormat.format(settings.lastAttempt!)})'} : ${settings.lastError}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _entriesSection() {
    if (_entriesError != null) {
      return Padding(padding: const EdgeInsets.all(8), child: Text(_entriesError!, style: const TextStyle(color: Colors.redAccent)));
    }
    final entries = _entries;
    if (entries == null) {
      return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    }
    if (entries.isEmpty) {
      return const Padding(padding: EdgeInsets.all(8), child: Text('Aucune sauvegarde sur cette destination'));
    }
    return Column(
      children: [
        for (final entry in entries)
          ListTile(
            key: ValueKey(entry.id),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.archive_outlined),
            title: Text(_secondsFormat.format(entry.createdAt)),
            subtitle: Text(entry.size < 1024 * 1024
                ? '${(entry.size / 1024).toStringAsFixed(0)} Ko'
                : '${(entry.size / (1024 * 1024)).toStringAsFixed(1)} Mo'),
            trailing: PopupMenuButton<String>(
              onSelected: (action) => action == 'restore' ? _restoreEntry(entry) : _deleteEntry(entry),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'restore', child: Text('Restaurer')),
                PopupMenuItem(value: 'delete', child: Text('Supprimer')),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final busy = _busyLabel != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Sauvegarde et restauration')),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Destination', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _destinationTile(
                      type: BackupDestinationType.drive,
                      icon: Icons.add_to_drive,
                      title: 'Google Drive',
                      subtitle: !DriveAuth.isAvailable
                          ? 'Indisponible dans cette version de l\'application'
                          : settings.destination == BackupDestinationType.drive && settings.driveAccount != null
                              ? 'Connecté : ${settings.driveAccount}'
                              : 'Dossier privé de l\'application, dans votre Drive',
                      enabled: DriveAuth.isAvailable,
                    ),
                    if (FolderBackupDestination.isSupported)
                      _destinationTile(
                        type: BackupDestinationType.folder,
                        icon: Icons.folder_open,
                        title: 'Dossier de mon choix',
                        subtitle: settings.destination == BackupDestinationType.folder && settings.folderName != null
                            ? settings.folderName!
                            : 'Stockage interne, carte SD ou dossier synchronisé',
                      ),
                    _destinationTile(
                      type: BackupDestinationType.none,
                      icon: Icons.cloud_off,
                      title: 'Aucune',
                      subtitle: 'Pas de sauvegarde automatique',
                    ),
                    if (settings.isConfigured) ...[
                      const SizedBox(height: 16),
                      Text('Fréquence automatique', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final frequency in BackupFrequency.values)
                            ChoiceChip(
                              label: Text(frequency.label),
                              selected: settings.frequency == frequency,
                              onSelected: busy ? null : (_) => _setFrequency(frequency),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Seules les ${BackupService.keepCount} sauvegardes les plus récentes sont conservées. '
                        'Rien n\'est envoyé si vos données n\'ont pas changé.'
                        '${Platform.isIOS ? ' Sur iPhone, c\'est iOS qui choisit le moment des sauvegardes en arrière-plan ; une sauvegarde en retard est aussi rattrapée à l\'ouverture de l\'application.' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      _statusCard(),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: busy ? null : () => _backupNow(),
                        icon: const Icon(Icons.backup),
                        label: const Text('Sauvegarder maintenant'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: busy ? null : _toggleEntries,
                        icon: Icon(_showEntries ? Icons.expand_less : Icons.history),
                        label: Text(_showEntries ? 'Masquer mes sauvegardes' : 'Mes sauvegardes / Restaurer'),
                      ),
                      if (_showEntries) _entriesSection(),
                    ],
                    const Divider(height: 40),
                    Text('Restauration', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Restaurer remplace toutes vos données actuelles. Pour ajouter les données d\'un fichier aux vôtres, utilisez « Importer des données » du menu.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: busy ? null : _restoreFromFile,
                      icon: const Icon(Icons.restore),
                      label: const Text('Restaurer depuis un fichier'),
                    ),
                    if (settings.destination == BackupDestinationType.drive) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: busy ? null : _signOutDrive,
                        icon: const Icon(Icons.logout),
                        label: const Text('Se déconnecter de Google'),
                      ),
                    ],
                  ],
                ),
                if (busy)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black54,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(_busyLabel!),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
