import 'package:material_ui/material_ui.dart';

import '../widgets/splash_stage.dart';

class FoodgoSplashScreen extends StatefulWidget {
  const FoodgoSplashScreen({super.key});

  @override
  State<FoodgoSplashScreen> createState() => _FoodgoSplashScreenState();
}

class _FoodgoSplashScreenState extends State<FoodgoSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _largeBurgerOffset;
  late final Animation<double> _largeBurgerOpacity;
  late final Animation<Offset> _smallBurgerOffset;
  late final Animation<double> _smallBurgerOpacity;
  late final Animation<double> _smallBurgerScale;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      duration: const Duration(milliseconds: 1150),
      vsync: this,
    );
    _logoOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.10, 0.58, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.10, 0.66, curve: Curves.easeOutBack),
      ),
    );
    _largeBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.34), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.24, 0.86, curve: Curves.easeOutCubic),
          ),
        );
    _largeBurgerOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.24, 0.74, curve: Curves.easeOut),
    );
    _smallBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.42), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.42, 1, curve: Curves.easeOutCubic),
          ),
        );
    _smallBurgerOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.42, 0.88, curve: Curves.easeOut),
    );
    _smallBurgerScale = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.42, 1, curve: Curves.easeOutBack),
      ),
    );
    _entrance.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_entrance.isCompleted) {
      _entrance.value = 1;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Splash screen',
                    style: TextStyle(
                      color: Color(0xFF858585),
                      fontFamily: 'Roboto',
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: SplashStage(
                            logoOpacity: _logoOpacity,
                            logoScale: _logoScale,
                            largeBurgerOffset: _largeBurgerOffset,
                            largeBurgerOpacity: _largeBurgerOpacity,
                            smallBurgerOffset: _smallBurgerOffset,
                            smallBurgerOpacity: _smallBurgerOpacity,
                            smallBurgerScale: _smallBurgerScale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
