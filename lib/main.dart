import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'state/cart_controller.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final lobsterLicense = await rootBundle.loadString(
      'assets/fonts/OFL-Lobster.txt',
    );
    yield LicenseEntryWithLineBreaks(['Lobster'], lobsterLicense);
    final poppinsLicense = await rootBundle.loadString(
      'assets/fonts/OFL-Poppins.txt',
    );
    yield LicenseEntryWithLineBreaks(['Poppins'], poppinsLicense);
  });
  runApp(const FoodgoApp());
}

class FoodgoApp extends StatefulWidget {
  const FoodgoApp({super.key});

  @override
  State<FoodgoApp> createState() => _FoodgoAppState();
}

class _FoodgoAppState extends State<FoodgoApp> {
  late final FoodgoCartController _cart = FoodgoCartController();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FoodgoCartScope(
      controller: _cart,
      child: MaterialApp(
        title: 'Foodgo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
        ),
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (context) => const SplashScreen(),
          FoodgoHomeScreen.routeName: (context) => const FoodgoHomeScreen(),
        },
      ),
    );
  }
}
