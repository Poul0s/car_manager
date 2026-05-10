// lib/pages/cars_page.dart
import 'package:car_manager/database.dart' show Car;
import 'package:car_manager/pages/Cars/CarsListPage.dart';
import 'package:car_manager/pages/Cars/CarDetailPage.dart';
import 'package:flutter/material.dart';

class CarsNavigator extends StatelessWidget {
  const CarsNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      // Définit la page initiale de ce navigator local
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/car-detail':
            final car = settings.arguments as Car?;
            return MaterialPageRoute(
              builder: (_) => CarDetailPage(car: car),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => const CarsListPage(),
            );
        }
      },
    );
  }
}