import 'package:car_manager/pages/Expense/ExpenseNavigator.dart';
import 'package:car_manager/pages/Cars/CarsNavigator.dart';
import 'package:car_manager/navbar.dart';
import 'package:car_manager/pages/Statistics/Statistics.dart';
import 'package:flutter/material.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const CarsNavigator(),
    const ExpenseNavigator(),
    const StatsPage(),
  ];

  void _navigateTo(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavBarPage(
      currentIndex: _currentIndex,
      onNavigate: _navigateTo,
      body: _pages[_currentIndex],
    );
  }
}