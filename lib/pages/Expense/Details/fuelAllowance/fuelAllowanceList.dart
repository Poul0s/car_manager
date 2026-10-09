import 'package:car_manager/database.dart';
import 'package:car_manager/fuelAllowanceManager.dart';
import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Primes essence d'une voiture (en général une seule : celle de l'employeur actuel).
class FuelAllowanceListPage extends StatelessWidget {
  const FuelAllowanceListPage({super.key, required this.car});

  final Car car;

  static (String, Color) statusLabel(FuelAllowanceStatus status) => switch (status) {
        FuelAllowanceStatus.active => ('En cours', Colors.green),
        FuelAllowanceStatus.upcoming => ('À venir', Colors.blue),
        FuelAllowanceStatus.ended => ('Terminée', Colors.grey),
      };

  @override
  Widget build(BuildContext context) {
    final carProvider = context.watch<CarProvider>();
    final dateFormat = DateFormat('dd/MM/yyyy');

    return FutureBuilder<List<FuelAllowance>>(
      future: carProvider.reader.getCarFuelAllowances(car.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }

        final allowances = snapshot.data ?? [];

        return Scaffold(
          appBar: AppBar(title: const Text('Prime essence')),
          body: allowances.isEmpty
              ? const Center(child: Text('Aucune prime essence', style: TextStyle(fontSize: 18)))
              : ListView.builder(
                  itemCount: allowances.length,
                  itemBuilder: (context, index) {
                    final allowance = allowances[index];
                    final (statusText, statusColor) = statusLabel(fuelAllowanceStatus(allowance, DateTime.now()));
                    return ListTile(
                      leading: const Icon(Icons.card_giftcard, color: Colors.teal),
                      title: Text('${allowance.label.isEmpty ? 'Prime essence' : allowance.label} - ${allowance.amount.toStringAsFixed(2)} €/mois'),
                      subtitle: Text('Depuis le ${dateFormat.format(allowance.firstPayment)}'
                          '${allowance.lastPayment == null ? '' : ' jusqu\'au ${dateFormat.format(allowance.lastPayment!)}'}'),
                      trailing: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600)),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/special/fuelAllowance',
                        arguments: FuelAllowancePageArguments(car: car, allowanceId: allowance.id),
                      ),
                    );
                  },
                ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
            tooltip: 'Ajouter',
            onPressed: () => Navigator.pushNamed(
              context,
              '/special/fuelAllowance',
              arguments: FuelAllowancePageArguments(car: car, allowanceId: null),
            ),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
