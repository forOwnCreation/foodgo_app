import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:foodgo_app/main.dart';
import 'package:foodgo_app/screens/home_screen.dart';
import 'package:foodgo_app/screens/splash_screen.dart';
import 'package:foodgo_app/widgets/splash_burgers_widget.dart';
import 'package:foodgo_app/widgets/foodgo_wordmark.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Foodgo opens on the animated splash with bundled burger art', (
    tester,
  ) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(FoodgoWordmark), findsOneWidget);
    expect(find.byType(SplashBurgersWidget), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/burger_large.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/burger_small.png')),
      findsOneWidget,
    );
  });

  testWidgets('splash timer navigates to the home route', (tester) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(FoodgoHomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('splash entrance respects the reduced-motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const SplashScreen(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.byType(SplashBurgersWidget), findsOneWidget);
  });

  testWidgets('missing burger assets display a fallback icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 360,
          height: 760,
          child: SplashBurgersWidget(
            largeBurgerAsset: 'assets/images/not-found-large.png',
            smallBurgerAsset: 'assets/images/not-found-small.png',
            largeBurgerOffset: const AlwaysStoppedAnimation(Offset.zero),
            largeBurgerOpacity: const AlwaysStoppedAnimation(1),
            smallBurgerOffset: const AlwaysStoppedAnimation(Offset.zero),
            smallBurgerOpacity: const AlwaysStoppedAnimation(1),
            smallBurgerScale: const AlwaysStoppedAnimation(1),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.lunch_dining), findsNWidgets(2));
  });
}
