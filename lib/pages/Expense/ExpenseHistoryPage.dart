import 'package:car_manager/database.dart';
import 'package:car_manager/fuel_analysis.dart';
import 'package:car_manager/pages/Expense/Details/FuelAnalysis.dart';
import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';

class ExpenseHistoryPage extends StatefulWidget {
  const ExpenseHistoryPage({super.key, required this.car, this.category});

  final Car car;
  final String? category;

  @override
  State<ExpenseHistoryPage> createState() => _ExpenseHistoryPageState();
}

/// « 7.2 L/100 km sur 512 km depuis le 12/09 » : consommation depuis le plein complet précédent.
String _consumptionLine(FuelSegment s) =>
    '${s.consumption.toStringAsFixed(1)} L/100 km sur ${s.km} km depuis le ${DateFormat('dd/MM').format(s.from)}${s.containsGenerated ? " (estimé)" : ""}';

class _ExpenseHistoryPageState extends State<ExpenseHistoryPage> {
  @override
  Widget build(BuildContext context) {
    final carProvider = context.watch<CarProvider>();
    
    Future<List<TransactionWithDetails>> getTransactions() async {
      return switch (widget.category) {
        'fuel' => await carProvider.reader.getCarFuelHistory(widget.car.id),
        'maintenance' => await carProvider.reader.getCarMaintenanceHistory(widget.car.id, null),
        'repair' => await carProvider.reader.getCarRepairHistory(widget.car.id),
        'carpooling' => await carProvider.reader.getCarCarpoolHistory(widget.car.id),
        'bonus' => await carProvider.reader.getCarBonusHistory(widget.car.id),
        // ... complete transac
        _ => await carProvider.reader.getCarTransactions(widget.car.id),
      };
    }

    return FutureBuilder<List<TransactionWithDetails>>(
      future: getTransactions(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        
        final transactions = snapshot.data ?? [];

        final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
        // consommation depuis le plein complet précédent, pour chaque plein complet (clé : id de la transaction du plein)
        final segmentByFill = widget.category == 'fuel'
            ? {for (final s in computeFuelSegments(transactions.whereType<FuelTransaction>())) s.end.transaction.id: s}
            : <int, FuelSegment>{};

        return Scaffold(
          appBar: AppBar(
            title: const Text('Transactions'),
            actions: [
              if (widget.category == 'fuel')
                IconButton(
                  tooltip: 'Analyse des pleins',
                  icon: const Icon(Icons.query_stats),
                  onPressed: () => Navigator.pushNamed(context, '/special/fuelAnalysis', arguments: widget.car),
                ),
            ],
          ),
          body: transactions.isEmpty
              ? const Center(
                  child: Text(
                    'Aucune transaction trouvée',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return switch (transaction) {
                      FuelTransaction(:final fuel)        => ListTile(
                        title: Row(children: [
                          Flexible(child: Text('Carburant - ${transaction.transaction.price}€${fuel.tankFull ? " (plein)" : ""}')),
                          if (fuel.generated) ...[const SizedBox(width: 8), const GeneratedFuelBadge()],
                        ]),
                        subtitle: Text('${dateFormat.format(transaction.transaction.date)} - ${fuel.fuelAmount}L${fuel.tankFull ? " (plein)" : ""}${transaction.transaction.kilometers != null ? " - ${transaction.transaction.kilometers}km" : ""}'
                            '${segmentByFill[transaction.transaction.id] != null ? "\n${_consumptionLine(segmentByFill[transaction.transaction.id]!)}" : ""}'),
                        isThreeLine: segmentByFill[transaction.transaction.id] != null,
                        onTap: () {
                          Navigator.pushNamed(context, '/transaction/fuel', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                        },
                      ),
                      MaintenanceTransaction(:final maintenance) => ListTile(
                        title: Text('Entretien ${maintenance.type} - ${transaction.transaction.price}€'),
                        subtitle: Text('${dateFormat.format(transaction.transaction.date)} - ${transaction.transaction.kilometers != null ? "${transaction.transaction.kilometers}km" : "Kilométrage inconnu"}'),
                        onTap: () {
                          Navigator.pushNamed(context, '/transaction/maintenance', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                        },
                      ),
                      InsuranceTransaction() => ListTile(
                        leading: const Icon(Icons.shield, color: Colors.red),
                        title: Text('Assurance - ${transaction.transaction.price}€'),
                        subtitle: Text(dateFormat.format(transaction.transaction.date)),
                        onTap: () {
                          final insuranceId = transaction.insurance.insuranceId;
                          if (insuranceId != null) {
                            Navigator.pushNamed(context, '/special/insurance', arguments: InsurancePageArguments(car: widget.car, insuranceId: insuranceId));
                          } else {
                            Navigator.pushNamed(context, '/special/insuranceList', arguments: widget.car);
                          }
                        },
                      ),
                      BonusTransaction(:final bonus) => ListTile(
                        leading: const Icon(Icons.monetization_on, color: Colors.amber),
                        title: Text('Bonus ${bonus.title} - +${transaction.transaction.price}€'),
                        subtitle: Text(dateFormat.format(transaction.transaction.date)),
                        onTap: () {
                          Navigator.pushNamed(context, '/transaction/bonus', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                        },
                      ),
                      FuelAllowanceTransaction() => ListTile(
                        leading: const Icon(Icons.card_giftcard, color: Colors.teal),
                        title: Text('Prime essence - +${transaction.transaction.price}€'),
                        subtitle: Text(dateFormat.format(transaction.transaction.date)),
                        onTap: () {
                          Navigator.pushNamed(context, '/special/fuelAllowance', arguments: FuelAllowancePageArguments(car: widget.car, allowanceId: transaction.allowance.allowanceId));
                        },
                      ),
                      CarpoolTransaction(:final carpool) => ListTile(
                        leading: const Icon(Icons.people, color: Colors.green),
                        title: Text('Covoiturage ${carpool.departure} → ${carpool.arrival} - +${transaction.transaction.price}€'),
                        subtitle: Text('${DateFormat('dd/MM/yyyy').format(transaction.transaction.date)} - ${carpool.passengers} passager${carpool.passengers > 1 ? "s" : ""} - ${carpool.distanceKm % 1 == 0 ? carpool.distanceKm.toStringAsFixed(0) : carpool.distanceKm}km'),
                        onTap: () {
                          Navigator.pushNamed(context, '/transaction/carpooling', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                        },
                      ),
                      RepairTransaction(:final repair) => ListTile(
                        leading: const Icon(Icons.car_crash, color: Colors.purple),
                        title: Text('Réparation ${repair.title} - ${transaction.transaction.price}€'),
                        subtitle: Text('${dateFormat.format(transaction.transaction.date)}${repair.hasQuote ? " - devis" : ""}${transaction.transaction.kilometers != null ? " - ${transaction.transaction.kilometers}km" : ""}'),
                        onTap: () {
                          Navigator.pushNamed(context, '/transaction/repair', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                        },
                      ),
                      // ... ici completer avec d'autre transaction (ne pas supprimer le commentaire)


                      TransactionWithDetails()                    => ListTile(
                        title: Text('${transaction.transaction.category} - ${transaction.transaction.price}€'),
                        subtitle: Text('${transaction.transaction.date}'),
                        onTap: () {
                            Navigator.pushNamed(context, '/${transaction.transaction.category}', arguments: ExpensePageArguments(car: widget.car, transaction: transaction));
                          },
                        ),
                    };
                  },
                ),
          floatingActionButtonLocation: widget.category != null ? FloatingActionButtonLocation.endFloat : null,
          floatingActionButton: widget.category != null
              ? FloatingActionButton(
                  tooltip: 'Ajouter',
                  onPressed: () {
                    Navigator.pushNamed(context, '/transaction/${widget.category!}', arguments: ExpensePageArguments(car: widget.car, transaction: null));
                  },
                  child: const Icon(Icons.add),
                )
              : null,
        );
      }
    );
  }
}