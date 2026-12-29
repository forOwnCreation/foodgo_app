import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/foodgo_wordmark.dart';
import '../widgets/splash_burgers_widget.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const routeName = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _largeBurgerOffset;
  late final Animation<double> _largeBurgerOpacity;
  late final Animation<Offset> _smallBurgerOffset;
  late final Animation<double> _smallBurgerOpacity;
  late final Animation<double> _smallBurgerScale;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      duration: const Duration(milliseconds: 1450),
      vsync: this,
    );
    _logoOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.08, 0.52, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.08, 0.62, curve: Curves.easeOutBack),
      ),
    );
    _largeBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.32), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.2, 0.82, curve: Curves.easeOutCubic),
          ),
        );
    _largeBurgerOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.2, 0.72, curve: Curves.easeOut),
    );
    _smallBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.38), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.4, 1, curve: Curves.easeOutCubic),
          ),
        );
    _smallBurgerOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.4, 0.88, curve: Curves.easeOut),
    );
    _smallBurgerScale = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.4, 1, curve: Curves.easeOutBack),
      ),
    );
    _entrance.forward();

    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        final reduceMotion = MediaQuery.of(context).disableAnimations;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const FoodgoHomeScreen(),
            transitionDuration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 450),
            reverseTransitionDuration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 450),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Complete the splash entrance immediately when reduced motion is enabled.
    if (MediaQuery.of(context).disableAnimations && !_entrance.isCompleted) {
      _entrance.value = 1;
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.coralPink,
              AppColors.warmPink,
              AppColors.vibrantRed,
            ],
            stops: [0, 0.36, 1],
          ),
        ),
        child: SizedBox.expand(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      FoodgoWordmark(opacity: _logoOpacity, scale: _logoScale),
                      SplashBurgersWidget(
                        largeBurgerOffset: _largeBurgerOffset,
                        largeBurgerOpacity: _largeBurgerOpacity,
                        smallBurgerOffset: _smallBurgerOffset,
                        smallBurgerOpacity: _smallBurgerOpacity,
                        smallBurgerScale: _smallBurgerScale,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
