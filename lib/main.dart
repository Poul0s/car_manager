import 'package:car_manager/MainLayout.dart';
import 'package:car_manager/database.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // need it for database initialization

  final db = AppDatabase(); // initialize the database


  runApp(
    MultiProvider(
      providers:[
        ChangeNotifierProvider(create: (_) => CarProvider(db)),
      ],
      child: const MyApp()
    )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MainLayout(),
    );
  }
}


