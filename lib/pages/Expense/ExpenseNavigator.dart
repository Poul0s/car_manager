// lib/pages/expense_page.dart
import 'package:car_manager/database.dart';
import 'package:car_manager/pages/Expense/Details/Maintenance.dart';
import 'package:car_manager/pages/Expense/Details/Bonus.dart';
import 'package:car_manager/pages/Expense/Details/Carpooling.dart';
import 'package:car_manager/pages/Expense/Details/Repair.dart';
import 'package:car_manager/pages/Expense/Details/fuelAllowance/fuelAllowance.dart';
import 'package:car_manager/pages/Expense/Details/fuelAllowance/fuelAllowanceList.dart';
import 'package:car_manager/pages/Expense/Details/insurance/insurance.dart';
import 'package:car_manager/pages/Expense/Details/insurance/insuranceList.dart';
import 'package:car_manager/pages/Expense/ExpenseHistoryPage.dart';
import 'package:car_manager/pages/Expense/ExpensePage.dart';
import 'package:car_manager/pages/Expense/Details/Fuel.dart';
import 'package:car_manager/pages/Expense/Details/FuelAnalysis.dart';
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

class InsurancePageArguments {
  final Car car;
  final int? insuranceId;

  InsurancePageArguments({required this.car, this.insuranceId});
}

class FuelAllowancePageArguments {
  final Car car;
  final int? allowanceId;

  FuelAllowancePageArguments({required this.car, this.allowanceId});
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

          case '/transaction/bonus':
            final arguments = settings.arguments as ExpensePageArguments;
            return MaterialPageRoute(
              builder: (_) => BonusPage(car: arguments.car, transaction: arguments.transaction as BonusTransaction?),
            );

          case '/transaction/carpooling':
            final arguments = settings.arguments as ExpensePageArguments;
            return MaterialPageRoute(
              builder: (_) => CarpoolingPage(car: arguments.car, transaction: arguments.transaction as CarpoolTransaction?),
            );

          case '/transaction/repair':
            final arguments = settings.arguments as ExpensePageArguments;
            return MaterialPageRoute(
              builder: (_) => RepairPage(car: arguments.car, transaction: arguments.transaction as RepairTransaction?),
            );

          case '/special/fuelAnalysis':
            final car = settings.arguments as Car;
            return MaterialPageRoute(
              builder: (_) => FuelAnalysisPage(car: car),
            );

          case '/special/insuranceList':
            final car = settings.arguments as Car;
            return MaterialPageRoute(
              builder: (_) => InsuranceListPage(car: car),
            );

          case '/special/fuelAllowanceList':
            final car = settings.arguments as Car;
            return MaterialPageRoute(
              builder: (_) => FuelAllowanceListPage(car: car),
            );

          case '/special/fuelAllowance':
            final arguments = settings.arguments as FuelAllowancePageArguments;
            return MaterialPageRoute(
              builder: (_) => FuelAllowancePage(car: arguments.car, allowanceId: arguments.allowanceId),
            );

          case '/special/insurance':
            final arguments = settings.arguments as InsurancePageArguments;
            return MaterialPageRoute(
              builder: (_) => InsurancePage(car: arguments.car, insuranceId: arguments.insuranceId),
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