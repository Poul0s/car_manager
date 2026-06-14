// lib/pages/expense_page.dart
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Expense/Details/Maintenance.dart';
import 'package:car_manager/pages/Expense/ExpenseHistoryPage.dart';
import 'package:car_manager/pages/Expense/ExpensePage.dart';
import 'package:car_manager/pages/Expense/Details/Fuel.dart';
import 'package:flutter/material.dart';

class ExpenseHistoryArguments {
  final Car car;
  final String? category;

  ExpenseHistoryArguments({required this.car, this.category});
}

class ExpensePageArguments {
  final Car car;
  final TransactionWithDetails? transaction;

  ExpensePageArguments({required this.car, this.transaction});
}

class ExpenseNavigator extends StatelessWidget {
  const ExpenseNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      // Définit la page initiale de ce navigator local
      onGenerateRoute: (settings) {
        // ... complete transaction
        switch (settings.name) {
          case '/transaction/fuel':
            final arguments = settings.arguments as ExpensePageArguments;
            return MaterialPageRoute(
              builder: (_) => FuelPage(car: arguments.car, transaction: arguments.transaction as FuelTransaction?),
            );

          case '/transaction/maintenance':
            final arguments = settings.arguments as ExpensePageArguments;
            return MaterialPageRoute(
              builder: (_) => MaintenancePage(car: arguments.car, transaction: arguments.transaction as MaintenanceTransaction?),
            );


          case '/show-history':
              final arguments = settings.arguments as ExpenseHistoryArguments;
              return MaterialPageRoute(
                builder: (_) => ExpenseHistoryPage(car: arguments.car, category: arguments.category),
              );
          default:
            return MaterialPageRoute(
              builder: (_) => const ExpensePage(),
            );
        }
      },
    );
  }
}