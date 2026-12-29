import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foodgo_app/main.dart';

void main() {
  testWidgets('Foodgo splash shows its wordmark and bundled burger artwork', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.text('Splash screen'), findsOneWidget);
    expect(find.byKey(const ValueKey('large-burger')), findsOneWidget);
    expect(find.byKey(const ValueKey('small-burger')), findsOneWidget);
  });

  testWidgets('splash entrance respects the reduced-motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const FoodgoSplashScreen(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.byKey(const ValueKey('large-burger')), findsOneWidget);
    expect(find.byKey(const ValueKey('small-burger')), findsOneWidget);
  });
}
