import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gymflow/main.dart';
import 'package:gymflow/providers/fitness_provider.dart';

void main() {
  testWidgets('App loads and shows DAILY GAINS dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FitnessProvider()),
        ],
        child: const DailyGymGainsApp(),
      ),
    );

    expect(find.text('DAILY GAINS'), findsOneWidget);
    expect(find.text('DASHBOARD'), findsOneWidget);
  });
}
