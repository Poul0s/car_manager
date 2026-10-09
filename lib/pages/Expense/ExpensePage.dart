import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/widget/VehicleSelector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({Key? key}) : super(key: key);

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  int _selectedIndex = 0;
  int? _selectedCarId;

  final List<Map<String, dynamic>> expenses = [
    {'icon': Icons.local_gas_station, 'label': 'Essence', 'color': Colors.blue, 'category': 'fuel'},
    {'icon': Icons.build, 'label': 'Entretien', 'color': Colors.orange, 'category': 'maintenance'},
    {'icon': Icons.shield, 'label': 'Assurance', 'color': Colors.red, 'category': 'insurance'},
    {'icon': Icons.directions_car, 'label': 'Réparation', 'color': Colors.purple, 'category': 'repair'},
  ];

  final List<Map<String, dynamic>> gains = [
    {'icon': Icons.people, 'label': 'Covoiturage', 'color': Colors.green, 'category': 'carpooling'},
    {'icon': Icons.card_giftcard, 'label': 'Prime essence', 'color': Colors.teal, 'category': 'fuel_allowance'},
    {'icon': Icons.monetization_on, 'label': 'Bonus', 'color': Colors.amber, 'category': 'bonus'},
  ];

  @override
  Widget build(BuildContext context) {
    final carProvider = context.watch<CarProvider>();
    List<Map<String, dynamic>> items = _selectedIndex == 0 ? expenses : gains;
    final selectedCarId = _selectedCarId ?? (carProvider.cars.isNotEmpty ? carProvider.cars.first.id : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: VehicleSelector(vehicles: carProvider.cars, selectedVehicleId: selectedCarId, onVehicleSelected: (id) => setState(() => _selectedCarId = id))
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(label: Text('Dépense'), value: 0),
                ButtonSegment(label: Text('Gain'), value: 1),
              ],
              selected: {_selectedIndex},
              onSelectionChanged: (Set<int> newSelection) {
                setState(() => _selectedIndex = newSelection.first);
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildCategoryButton(
                  icon: items[index]['icon'],
                  label: items[index]['label'],
                  color: items[index]['color'],
                  selectedCarId: selectedCarId,
                  category: items[index]['category'],
                  carProvider: carProvider,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton({
    required IconData icon,
    required String label,
    required Color color,
    required int? selectedCarId, 
    String? category,
    required CarProvider carProvider,
  }) {
    return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Material(
            color: color,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (selectedCarId != null) {
                  if (category != null) {
                    if (category == 'insurance') {
                      Navigator.pushNamed(context, '/special/insuranceList', arguments: carProvider.cars.firstWhere((car) => car.id == selectedCarId));
                    } else if (category == 'fuel_allowance') {
                      Navigator.pushNamed(context, '/special/fuelAllowanceList', arguments: carProvider.cars.firstWhere((car) => car.id == selectedCarId));
                    } else {
                      Navigator.pushNamed(context, '/show-history', arguments: ExpenseHistoryArguments(car: carProvider.cars.firstWhere((car) => car.id == selectedCarId), category: category));
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Action pour "$label" non implémentée')),
                    );
                  }
                }
              },
              child: SizedBox(
                width: 100,
                height: 100,
                child: Icon(icon, size: 40, color: Colors.white)
              ),
            )
          ),
          const SizedBox(height: 12),
          Text(label, textAlign: TextAlign.center),
        ],
      );
  }
}