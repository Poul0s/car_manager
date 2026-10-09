import 'package:provider/provider.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';

class CarsListPage extends StatefulWidget {
  const CarsListPage({super.key});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  @override
  State<CarsListPage> createState() => _CarsListPageState();
}

class _CarsListPageState extends State<CarsListPage> {
  @override
  Widget build(BuildContext context) {
    final carProvider = context.watch<CarProvider>();
    
    return Scaffold(
      body: carProvider.numberOfCars == 0
          ? const Center(
              child: Text(
                'Aucune voiture trouvée',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: carProvider.numberOfCars,
              itemBuilder: (context, index) {
                final car = carProvider.cars[index];
                return ListTile(
                  title: Text('${car.brand} - ${car.licensePlate}'),
                  subtitle: Text('Modèle : ${car.model ?? "N/D"} - Année : ${car.year ?? "N/D"}'),
                  onTap: () {
                    Navigator.pushNamed(context, '/car-detail', arguments: car);
                  },
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Créer',
        onPressed: () {
          Navigator.pushNamed(context, '/car-detail', arguments: null);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}