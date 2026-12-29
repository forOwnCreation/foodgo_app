import 'dart:async';
import 'dart:math' as math;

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
    with TickerProviderStateMixin {
  static const _sequenceDuration = Duration(milliseconds: 3200);

  late final AnimationController _sequence;
  late final AnimationController _ambient;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoShimmer;
  late final Animation<Offset> _largeBurgerOffset;
  late final Animation<double> _largeBurgerOpacity;
  late final Animation<double> _largeBurgerRotation;
  late final Animation<Offset> _smallBurgerOffset;
  late final Animation<double> _smallBurgerOpacity;
  late final Animation<double> _smallBurgerScale;
  Timer? _navigationTimer;
  bool _reduceMotion = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    // The timeline stages the wordmark, shimmer, burgers, and idle drift.
    // Separate ambient motion keeps the gradient and glows breathing throughout.
    _sequence = AnimationController(duration: _sequenceDuration, vsync: this);
    _ambient = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat();
    _logoOpacity = CurvedAnimation(
      parent: _sequence,
      curve: const Interval(0, 0.28125, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(
        parent: _sequence,
        curve: const Interval(0, 0.28125, curve: Curves.easeOutBack),
      ),
    );
    _logoShimmer = Tween<double>(begin: -0.25, end: 1.25).animate(
      CurvedAnimation(
        parent: _sequence,
        curve: const Interval(0.28125, 0.5, curve: Curves.easeInOut),
      ),
    );
    _largeBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _sequence,
            curve: const Interval(0.125, 0.40625, curve: Curves.easeOutBack),
          ),
        );
    _largeBurgerOpacity = CurvedAnimation(
      parent: _sequence,
      curve: const Interval(0.125, 0.40625, curve: Curves.easeOut),
    );
    _largeBurgerRotation = Tween<double>(begin: -0.08, end: 0).animate(
      CurvedAnimation(
        parent: _sequence,
        curve: const Interval(0.125, 0.40625, curve: Curves.easeOutBack),
      ),
    );
    _smallBurgerOffset =
        Tween<Offset>(begin: const Offset(0.2, 0.6), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _sequence,
            curve: const Interval(0.1875, 0.46875, curve: Curves.easeOutBack),
          ),
        );
    _smallBurgerOpacity = CurvedAnimation(
      parent: _sequence,
      curve: const Interval(0.1875, 0.46875, curve: Curves.easeOut),
    );
    _smallBurgerScale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(
        parent: _sequence,
        curve: const Interval(0.1875, 0.46875, curve: Curves.elasticOut),
      ),
    );

    _sequence.forward();
    // Keep navigation independent of motion so it still occurs for reduced motion.
    _navigationTimer = Timer(_sequenceDuration, _navigateToHome);
  }

  void _navigateToHome() {
    if (!mounted || _hasNavigated) {
      return;
    }
    _hasNavigated = true;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final transition = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 600);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const FoodgoHomeScreen(),
        transitionDuration: transition,
        reverseTransitionDuration: transition,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_reduceMotion) {
      _reduceMotion = true;
      _sequence.value = 1;
      _ambient.stop();
      _ambient.value = 0;
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _sequence.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _ambient,
        builder: (context, child) {
          final breath = _reduceMotion
              ? 0.0
              : (math.sin(2 * math.pi * _ambient.value) + 1) / 2;
          final topColor = Color.lerp(
            AppColors.coralPink,
            AppColors.warmPink,
            breath * 0.08,
          )!;
          final bottomColor = Color.lerp(
            AppColors.vibrantRed,
            const Color(0xFFE62436),
            breath * 0.08,
          )!;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [topColor, bottomColor],
              ),
            ),
            child: child,
          );
        },
        child: SizedBox.expand(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: -width * 0.22,
                      top: height * 0.1,
                      child: _PulseGlow(
                        animation: _ambient,
                        size: width * 0.82,
                        phase: 0,
                      ),
                    ),
                    Positioned(
                      right: -width * 0.3,
                      top: height * 0.36,
                      child: _PulseGlow(
                        animation: _ambient,
                        size: width * 0.9,
                        phase: 1.4,
                      ),
                    ),
                    FoodgoWordmark(
                      opacity: _logoOpacity,
                      scale: _logoScale,
                      shimmer: _logoShimmer,
                    ),
                    SplashBurgersWidget(
                      largeBurgerOffset: _largeBurgerOffset,
                      largeBurgerOpacity: _largeBurgerOpacity,
                      largeBurgerRotation: _largeBurgerRotation,
                      smallBurgerOffset: _smallBurgerOffset,
                      smallBurgerOpacity: _smallBurgerOpacity,
                      smallBurgerScale: _smallBurgerScale,
                      idlePhase: _sequence,
                      reduceMotion: _reduceMotion,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PulseGlow extends StatelessWidget {
  const _PulseGlow({
    required this.animation,
    required this.size,
    required this.phase,
  });

  final Animation<double> animation;
  final double size;
  final double phase;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color(0x35FFFFFF), Color(0x00FFFFFF)],
          ),
        ),
      ),
      builder: (context, child) {
        final pulse = (math.sin(2 * math.pi * animation.value + phase) + 1) / 2;
        return Transform.scale(scale: 0.92 + pulse * 0.12, child: child);
      },
    );
  }
}
