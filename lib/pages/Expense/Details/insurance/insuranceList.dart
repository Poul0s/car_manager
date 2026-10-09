import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';

class InsuranceListPage extends StatefulWidget {
  const InsuranceListPage({super.key, required this.car});

  final Car car;

  @override
  State<InsuranceListPage> createState() => _InsuranceListPageState();
}

class _InsuranceListPageState extends State<InsuranceListPage> {
  @override
  Widget build(BuildContext context) {
    final carProvider = context.watch<CarProvider>();
    
    Future<List<InsuranceData>> getInsurances() async {
      return await carProvider.reader.getCarInsurances(widget.car.id);
    }

    return FutureBuilder<List<InsuranceData>>(
      future: getInsurances(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        
        final insurances = snapshot.data ?? [];

        final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

        return Scaffold(
          appBar: AppBar(title: const Text('Assurances')),
          body: insurances.isEmpty
              ? const Center(
                  child: Text(
                    'Aucune assurance trouvée',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: insurances.length,
                  itemBuilder: (context, index) {
                    final insurance = insurances[index];
                    return ListTile(
                      title: Text('Assurance - ${insurance.company} (${insurance.type})'),
                      subtitle: Text('${dateFormat.format(insurance.firstPayment)} - ${insurance.lastPayment == null ? "" : dateFormat.format(insurance.lastPayment!)}'),
                      trailing: Icon(
                        insurance.active ? Icons.check_circle : Icons.cancel,
                        color: insurance.active ? Colors.green : Colors.grey,
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/special/insurance',
                          arguments: InsurancePageArguments(car: widget.car, insuranceId: insurance.id),
                        );
                      },
                    );
                  },
                ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
                  tooltip: 'Ajouter',
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/special/insurance',
                      arguments: InsurancePageArguments(car: widget.car, insuranceId: null),
                    );
                  },
                  child: const Icon(Icons.add),
                ),
        );
      }
    );
  }
}