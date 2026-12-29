import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:foodgo_app/main.dart';
import 'package:foodgo_app/screens/foodgo_splash_screen.dart';
import 'package:foodgo_app/widgets/animated_burger_artwork.dart';
import 'package:foodgo_app/widgets/foodgo_wordmark.dart';

void main() {
  testWidgets('Foodgo splash reveals its original burger artwork', (
    tester,
  ) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.text('Splash screen'), findsOneWidget);
    expect(find.byType(FoodgoWordmark), findsOneWidget);
    expect(find.byType(AnimatedBurgerArtwork), findsNWidgets(2));
    expect(
      find.image(const AssetImage('assets/images/burger-stack.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/burger-classic.png')),
      findsOneWidget,
    );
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
    expect(find.byType(AnimatedBurgerArtwork), findsNWidgets(2));
  });
}
