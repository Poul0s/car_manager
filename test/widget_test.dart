import 'package:car_manager/database.dart';
import 'package:car_manager/main.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:car_manager/services/car_service.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Car Manager app smoke test', (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final carProvider = CarProvider(db, CarService(db));
    addTearDown(carProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<CarProvider>.value(
        value: carProvider,
        child: const MyApp(),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.text('Mes voitures'), findsWidgets);
    expect(find.text('Aucune voiture trouvée'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
