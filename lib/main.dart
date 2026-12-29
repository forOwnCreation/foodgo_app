import 'package:material_ui/material_ui.dart';

import 'screens/foodgo_splash_screen.dart';

void main() {
  runApp(const FoodgoApp());
}

class FoodgoApp extends StatelessWidget {
  const FoodgoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foodgo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1D1D1D),
        fontFamily: 'Lobster',
      ),
      home: const FoodgoSplashScreen(),
    );
  }
}
