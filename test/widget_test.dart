import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:foodgo_app/data/addon_menu.dart';
import 'package:foodgo_app/data/food_menu.dart';
import 'package:foodgo_app/main.dart';
import 'package:foodgo_app/models/addon_item.dart';
import 'package:foodgo_app/screens/customize_burger_screen.dart';
import 'package:foodgo_app/screens/cart_screen.dart';
import 'package:foodgo_app/screens/home_screen.dart';
import 'package:foodgo_app/screens/payment_screen.dart';
import 'package:foodgo_app/screens/profile_screen.dart';
import 'package:foodgo_app/screens/product_details_screen.dart';
import 'package:foodgo_app/screens/splash_screen.dart';
import 'package:foodgo_app/screens/support_chat_screen.dart';
import 'package:foodgo_app/state/cart_controller.dart';
import 'package:foodgo_app/routes/app_pages.dart';
import 'package:foodgo_app/widgets/foodgo_wordmark.dart';
import 'package:foodgo_app/widgets/payment_success_dialog.dart';
import 'package:foodgo_app/widgets/realistic_burger_preview.dart';
import 'package:foodgo_app/widgets/splash_burgers_widget.dart';

Future<void> _settleAnimationsAndFonts(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await _waitForFonts(tester);
}

Future<void> _waitForFonts(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

Widget _homeApp() {
  return GetMaterialApp(
    initialBinding: FoodgoInitialBinding(),
    initialRoute: '/home',
    getPages: AppPages.pages,
    locale: const Locale('en', 'US'),
    supportedLocales: const [Locale('en', 'US')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
  );
}

Widget _routeApp(String route) => GetMaterialApp(
  initialBinding: FoodgoInitialBinding(),
  initialRoute: route,
  getPages: AppPages.pages,
  locale: const Locale('en', 'US'),
  supportedLocales: const [Locale('en', 'US')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
);

void _setLargeViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openFirstProduct(WidgetTester tester) async {
  await tester.pumpWidget(_homeApp());
  await _settleAnimationsAndFonts(tester);
  await tester.tap(find.byKey(const ValueKey('burger1')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  tearDown(Get.reset);

  test('menu preserves the requested assets, labels, and ratings', () {
    final menu = FoodMenu.items;
    expect(menu.map((item) => item.imagePath).toList(), [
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
    expect(menu.every((item) => item.description.trim().isNotEmpty), isTrue);
    expect(menu.every((item) => item.price > 0 && item.prepTime > 0), isTrue);
  });

  test('cart tracks quantity, spice, and calculated totals', () {
    final cart = CartController();

    cart.addOrder(
      item: FoodMenu.items.first,
      quantity: 2,
      spiceLevel: 0.8,
      addons: const [
        AddonItem(
          name: 'Tomato',
          imagePath: 'assets/images/addons/tomato.png',
          price: 0.75,
          isSelected: true,
        ),
      ],
    );

    expect(cart.itemCount, 2);
    expect(cart.items.single.unitPrice, 9.74);
    expect(cart.totalPrice, 19.48);
    expect(cart.items.single.addons.single.name, 'Tomato');
    expect(cart.items.single.spiceLabel, 'Hot');
    cart.updateQuantity(0, 3);
    expect(cart.itemCount, 3);
    expect(cart.totalPrice, 29.22);
    expect(
      () => cart.addOrder(
        item: FoodMenu.items.first,
        quantity: 11,
        spiceLevel: 0.5,
      ),
      throwsRangeError,
    );
    cart.removeOrderAt(0);
    expect(cart.itemCount, 0);
    expect(cart.totalPrice, 0);
  });

  test('addon options stay meat-free and have bundled illustrations', () async {
    final options = [...AddonMenu.toppings, ...AddonMenu.sides];
    expect(AddonMenu.toppings.map((item) => item.name), [
      'Tomato',
      'Onions',
      'Pickles',
      'Cheese',
      'Mushroom',
    ]);
    expect(AddonMenu.sides.map((item) => item.name), [
      'Fries',
      'Coleslaw',
      'Salad',
      'Onion Rings',
    ]);
    for (final item in options) {
      await rootBundle.load(item.imagePath);
    }
    await rootBundle.load('assets/images/custom_burger.png');
  });

  testWidgets('Foodgo opens on the splash with the supplied burger art', (
    tester,
  ) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 1500));
    await _waitForFonts(tester);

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
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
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
    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
  });

  testWidgets('customize route updates price and the existing shared cart', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    await tester.tap(find.byTooltip('Customize your burger'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CustomizeBurgerScreen), findsOneWidget);
    expect(
      find.text('Your Burger to Your Tastes. Ultimate Experience'),
      findsOneWidget,
    );
    expect(find.text('\$8.99'), findsOneWidget);
    expect(find.byType(RealisticBurgerPreview), findsOneWidget);
    expect(find.byKey(const ValueKey('custom-burger-art')), findsOneWidget);

    await tester.tap(find.byTooltip('Add Tomato'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('\$9.74'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('preview-ingredient-Tomato')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byTooltip('Add Fries'));
    await tester.tap(find.byTooltip('Add Fries'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('\$12.23'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Increase quantity'));
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('\$24.46'), findsOneWidget);

    await tester.tap(find.text('ORDER NOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(Get.currentRoute, '/home');
    expect(find.byTooltip('Cart, 2 items'), findsOneWidget);

    await tester.tap(find.byTooltip('Cart, 2 items'));
    await tester.pumpAndSettle();
    expect(find.text('Build Your Burger'), findsOneWidget);
    expect(find.textContaining('Tomato, Fries'), findsOneWidget);
    expect(find.text('\$24.46'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('custom burger portion control enforces 1 to 10', (tester) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Customize your burger'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.byTooltip('Decrease quantity'));
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pump();
    expect(find.text('Minimum order quantity is 1'), findsOneWidget);
    for (var index = 0; index < 9; index++) {
      await tester.tap(find.byTooltip('Increase quantity'));
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(find.text('10'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(find.text('Maximum 10 portions allowed per order'), findsOneWidget);
    await _waitForFonts(tester);
  });

  testWidgets('splash stages the wordmark and burger entrance', (tester) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 800));

    final wordmark = tester.widget<FoodgoWordmark>(find.byType(FoodgoWordmark));
    final burgers = tester.widget<SplashBurgersWidget>(
      find.byType(SplashBurgersWidget),
    );
    expect(wordmark.scale.value, greaterThan(0.5));
    expect(wordmark.scale.value, lessThan(1.2));
    expect(burgers.largeBurgerOffset.value.dy, lessThan(0.6));
    expect(burgers.smallBurgerOffset.value.dy, lessThan(0.6));
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == 'app_logo',
      ),
      findsOneWidget,
    );
  });

  testWidgets('home search and rating/category filters refine burgers', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    await tester.enterText(find.byType(TextField), 'Fried Chicken');
    await tester.pumpAndSettle();
    expect(find.text('Fried Chicken Burger'), findsOneWidget);
    expect(find.text("Wendy's Burger"), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter burgers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.tap(find.text('APPLY FILTERS'));
    await tester.pumpAndSettle();
    expect(find.text('Top rated burgers'), findsOneWidget);
    expect(find.text('Chicken Burger'), findsNothing);
    expect(find.text('Fried Chicken Burger'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Classic'));
    await tester.pumpAndSettle();
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('Hamburger'), findsNothing);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('tune filter can limit the menu by price', (tester) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    await tester.tap(find.byTooltip('Filter burgers'));
    await tester.pumpAndSettle();
    final priceSlider = tester.getRect(find.byType(Slider).last);
    await tester.tapAt(Offset(priceSlider.left + 20, priceSlider.center.dy));
    await tester.pumpAndSettle();
    await tester.tap(find.text('APPLY FILTERS'));
    await tester.pumpAndSettle();

    expect(find.text('Veggie Burger'), findsOneWidget);
    expect(find.text("Wendy's Burger"), findsNothing);
    expect(find.text('Chicken Burger'), findsNothing);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('home and product details fit a narrow phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('burger1')));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('details shows a Hero, prep time, spice, and price', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await _openFirstProduct(tester);

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(find.text("Wendy's Burger"), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    expect(find.text('Spicy level'), findsOneWidget);
    expect(find.text('\$8.99'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == 'assets/images/burger1.png',
      ),
      findsOneWidget,
    );
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('portion limits display the requested validation messages', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await _openFirstProduct(tester);

    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Minimum order quantity is 1'), findsOneWidget);

    for (var index = 0; index < 9; index++) {
      await tester.tap(find.byTooltip('Increase quantity'));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
    expect(find.text('\$89.90'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Maximum 10 portions allowed per order'), findsOneWidget);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('cart controls feed payment and successful checkout clears it', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await _openFirstProduct(tester);

    await tester.tap(find.text('ORDER NOW'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cart, 1 item'), findsOneWidget);

    await tester.tap(find.byTooltip('Cart, 1 item'));
    await tester.pumpAndSettle();
    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text("Wendy's Burger"), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.width == 64 &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/burger1.png',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip("Increase Wendy's Burger"));
    await tester.pumpAndSettle();
    expect(find.text('\$17.98'), findsOneWidget);
    await tester.tap(find.text('Proceed to Payment'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.text('Order summary'), findsOneWidget);
    expect(find.text('Taxes'), findsOneWidget);
    expect(find.text('Delivery fees'), findsOneWidget);
    expect(find.text('15 - 30mins'), findsOneWidget);
    expect(find.text('\$20.38'), findsNWidgets(2));

    await tester.tap(find.text('Debit card'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byTooltip('Search menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Veggie');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veggie Burger'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsOneWidget);

    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentSuccessDialog), findsOneWidget);
    expect(find.text('Success !'), findsOneWidget);
    expect(
      find.text(
        'Your payment was successful. A receipt for this purchase has been sent to your email.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Go Back'));
    await tester.pumpAndSettle();
    expect(find.byType(FoodgoHomeScreen), findsOneWidget);
    expect(find.byTooltip('Cart, empty'), findsOneWidget);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('profile and favorites navigation work', (tester) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen, skipOffstage: false), findsOneWidget);
    expect(find.text('Foodgo Guest', skipOffstage: false), findsNWidgets(2));
    await tester.tap(find.text('Edit Profile', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('profile-email'), skipOffstage: false),
      'guest2@foodgo.app',
    );
    await tester.tap(find.text('Save Profile', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('guest2@foodgo.app', skipOffstage: false), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customer support', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.byType(SupportChatScreen, skipOffstage: false), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen, skipOffstage: false), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(ProfileScreen, skipOffstage: false),
        matching: find.byTooltip('Back', skipOffstage: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Cheeseburger to favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Your favorite burgers'), findsOneWidget);
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('Hamburger'), findsNothing);

    await tester.tap(find.byTooltip('Remove Cheeseburger from favorites'));
    await tester.pumpAndSettle();
    expect(
      find.text('No favorites yet. Tap the heart on a burger to save it.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('empty cart shows a full-width menu action', (tester) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    await tester.tap(find.byTooltip('Cart, empty'));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Your Cart is Empty'), findsOneWidget);
    expect(find.text('Explore Menu'), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilledButton).last).width,
      greaterThan(200),
    );
    await tester.tap(find.text('Explore Menu'));
    await tester.pumpAndSettle();
  });

  testWidgets('support chat sends a message and replies after a delay', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_routeApp('/support'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, how can I help you?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('support-message-input')),
      'Could you check my delivery?',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Could you check my delivery?'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      find.text('Thanks for your message. We will check that for you shortly.'),
      findsOneWidget,
    );
  });

  testWidgets('home docked action stays anchored while search keyboard opens', (
    tester,
  ) async {
    _setLargeViewport(tester);
    await tester.pumpWidget(_homeApp());
    await _settleAnimationsAndFonts(tester);

    final before = tester.getCenter(find.byTooltip('Customize your burger')).dy;
    await tester.showKeyboard(find.byType(TextField).first);
    await tester.pump(const Duration(milliseconds: 250));
    final after = tester.getCenter(find.byTooltip('Customize your burger')).dy;
    expect(after, closeTo(before, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('details search opens another menu item', (tester) async {
    _setLargeViewport(tester);
    await _openFirstProduct(tester);

    await tester.tap(find.byTooltip('Search products'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Veggie');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veggie Burger'));
    await tester.pumpAndSettle();
    expect(find.text('Veggie Burger'), findsOneWidget);
    expect(find.text('12 min'), findsOneWidget);
    await _settleAnimationsAndFonts(tester);
  });

  testWidgets('splash timer navigates to the home route', (tester) async {
    await tester.pumpWidget(const FoodgoApp());
    await tester.pump(const Duration(milliseconds: 3200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FoodgoHomeScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(FoodgoHomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == 'app_logo',
      ),
      findsOneWidget,
    );
    await _waitForFonts(tester);
  });

  testWidgets('splash entrance respects the reduced-motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialBinding: FoodgoInitialBinding(),
        initialRoute: '/',
        getPages: AppPages.pages,
        locale: const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Foodgo'), findsOneWidget);
    expect(find.byType(SplashBurgersWidget), findsOneWidget);
  });

  testWidgets('reduced motion still auto-navigates after the splash delay', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialBinding: FoodgoInitialBinding(),
        initialRoute: '/',
        getPages: AppPages.pages,
        locale: const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SplashBurgersWidget), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3200));
    await tester.pumpAndSettle();
    expect(find.byType(FoodgoHomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    await _waitForFonts(tester);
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
