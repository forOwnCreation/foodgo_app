import 'package:material_ui/material_ui.dart';

class FoodgoHomeScreen extends StatelessWidget {
  const FoodgoHomeScreen({super.key});

  static const routeName = '/home';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foodgo')),
      body: const Center(child: Text('Welcome to Foodgo')),
    );
  }
}
