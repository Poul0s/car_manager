import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/claim_launcher.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _ClaimOption {
  final InsuranceData insurance;
  final List<Attachment> claimFiles;

  const _ClaimOption(this.insurance, this.claimFiles);

  bool get hasAnything =>
      (insurance.claimUrl?.isNotEmpty ?? false) ||
      (insurance.claimNote?.isNotEmpty ?? false) ||
      (insurance.claimAppPackage?.isNotEmpty ?? false) ||
      claimFiles.isNotEmpty;
}

/// Pour chaque assurance active de la voiture qui a un moyen de déclaration de sinistre configuré
/// (lien, indication, application, PDF du constat), affiche le texte ou les boutons correspondants.
/// N'affiche rien si aucune assurance n'en propose.
class ClaimInfoCard extends StatefulWidget {
  const ClaimInfoCard({super.key, required this.car});

  final Car car;

  @override
  State<ClaimInfoCard> createState() => _ClaimInfoCardState();
}

class _ClaimInfoCardState extends State<ClaimInfoCard> {
  late final Future<List<_ClaimOption>> _options = _load();

  /// Contrat actif : marqué actif et pas encore terminé.
  static bool _isActive(InsuranceData insurance) {
    if (!insurance.active) return false;
    final end = insurance.lastPayment;
    return end == null || !DateUtils.dateOnly(end).isBefore(DateUtils.dateOnly(DateTime.now()));
  }

  Future<List<_ClaimOption>> _load() async {
    final provider = context.read<CarProvider>();
    final insurances = await provider.reader.getCarInsurances(widget.car.id);
    final options = <_ClaimOption>[];
    for (final insurance in insurances.where(_isActive)) {
      final files = (await provider.attachments.forInsurance(insurance.id)).where((a) => a.kind == AttachmentKind.claim).toList();
      final option = _ClaimOption(insurance, files);
      if (option.hasAnything) options.add(option);
    }
    return options;
  }

  Future<void> _run(Future<bool> Function() action, String failureMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await action()) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<CarProvider>().attachments;

    return FutureBuilder<List<_ClaimOption>>(
      future: _options,
      builder: (context, snapshot) {
        final options = snapshot.data ?? const [];
        if (options.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in options)
              Card(
                key: ValueKey('claim_${option.insurance.id}'),
                color: Theme.of(context).colorScheme.secondaryContainer,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.assignment_late_outlined),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Constat — ${option.insurance.company}${option.insurance.type.isEmpty ? '' : ' (${option.insurance.type})'}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      if (option.insurance.claimNote?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 8),
                        SelectableText(option.insurance.claimNote!),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (option.insurance.claimUrl?.isNotEmpty ?? false)
                            OutlinedButton.icon(
                              onPressed: () => _run(() => ClaimLauncher.openUrl(option.insurance.claimUrl!), 'Impossible d\'ouvrir ce lien'),
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Déclarer en ligne'),
                            ),
                          if (option.insurance.claimAppPackage?.isNotEmpty ?? false)
                            OutlinedButton.icon(
                              onPressed: () => _run(
                                () => ClaimLauncher.launchApp(option.insurance.claimAppPackage!),
                                'Application introuvable : est-elle toujours installée ?',
                              ),
                              icon: const Icon(Icons.apps),
                              label: Text('Ouvrir ${option.insurance.claimAppName ?? 'l\'application'}'),
                            ),
                          for (final file in option.claimFiles)
                            OutlinedButton.icon(
                              onPressed: () => _run(() => service.open(file), 'Impossible d\'ouvrir ce fichier (aucune application compatible ou fichier introuvable)'),
                              icon: const Icon(Icons.picture_as_pdf),
                              label: Text(file.fileName, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
