import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:foodgo_app/main.dart';
import 'package:foodgo_app/screens/home_screen.dart';
import 'package:foodgo_app/screens/splash_screen.dart';
import 'package:foodgo_app/widgets/splash_burgers_widget.dart';
import 'package:foodgo_app/widgets/foodgo_wordmark.dart';

Future<void> _settleAnimationsAndFonts(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('home menu preserves the supplied asset order and item data', () {
    final menu = FoodgoHomeScreen.menuItems;
    expect(menu.map((item) => item.imageAsset).toList(), [
      'assets/images/burger1.png',
      'assets/images/burger2.png',
      'assets/images/burger3.png',
      'assets/images/burger4.png',
    ]);
    expect(menu.map((item) => item.title).toList(), [
      'Cheeseburger',
      'Hamburger',
      'Hamburger',
      'Hamburger',
    ]);
    expect(menu.map((item) => item.subtitle).toList(), [
      "Wendy's Burger",
      'Veggie Burger',
      'Chicken Burger',
      'Fried Chicken Burger',
    ]);
    expect(menu.map((item) => item.rating).toList(), [4.9, 4.8, 4.6, 4.5]);
  });

  testWidgets('Foodgo opens on the splash with the supplied burger art', (
    tester,
  ) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 1500));
    await _settleAnimationsAndFonts(tester);

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(FoodgoWordmark), findsOneWidget);
    expect(find.byType(SplashBurgersWidget), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/splash2.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/splash1.png')),
      findsOneWidget,
    );
  });

  testWidgets('home lists the supplied burgers and toggles favorites', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: FoodgoHomeScreen()));
    await _settleAnimationsAndFonts(tester);

    expect(find.text('Order your favourite burger'), findsOneWidget);
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('Hamburger'), findsNWidgets(3));
    expect(find.text("Wendy's Burger"), findsOneWidget);
    expect(find.text('Fried Chicken Burger'), findsOneWidget);

    await tester.tap(find.byTooltip('Add Cheeseburger to favorites'));
    await tester.pump();
    expect(
      find.byTooltip('Remove Cheeseburger from favorites'),
      findsOneWidget,
    );
  });

  testWidgets('home search, rating filter, and categories refine burgers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: FoodgoHomeScreen()));
    await _settleAnimationsAndFonts(tester);

    await tester.enterText(find.byType(TextField), 'Fried Chicken');
    await tester.pumpAndSettle();
    expect(find.text('Fried Chicken Burger'), findsOneWidget);
    expect(find.text('Wendy\'s Burger'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show top rated'));
    await tester.pumpAndSettle();
    expect(find.text('Top rated burgers'), findsOneWidget);
    expect(find.text('Chicken Burger'), findsNothing);
    expect(find.text('Fried Chicken Burger'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Beef'));
    await tester.pumpAndSettle();
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('Hamburger'), findsNothing);
  });

  testWidgets('home content fits a narrow phone viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: FoodgoHomeScreen()));
    await _settleAnimationsAndFonts(tester);

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
