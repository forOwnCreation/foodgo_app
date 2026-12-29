import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SplashBurgersWidget extends StatelessWidget {
  const SplashBurgersWidget({
    super.key,
    required this.largeBurgerOffset,
    required this.largeBurgerOpacity,
    required this.smallBurgerOffset,
    required this.smallBurgerOpacity,
    required this.smallBurgerScale,
    this.largeBurgerRotation = const AlwaysStoppedAnimation<double>(0),
    this.idlePhase = const AlwaysStoppedAnimation<double>(0),
    this.reduceMotion = false,
    this.largeBurgerAsset = 'assets/images/splash2.png',
    this.smallBurgerAsset = 'assets/images/splash1.png',
  });

  final Animation<Offset> largeBurgerOffset;
  final Animation<double> largeBurgerOpacity;
  final Animation<Offset> smallBurgerOffset;
  final Animation<double> smallBurgerOpacity;
  final Animation<double> smallBurgerScale;
  final Animation<double> largeBurgerRotation;
  final Animation<double> idlePhase;
  final bool reduceMotion;
  final String largeBurgerAsset;
  final String smallBurgerAsset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Let the larger stack bleed past the left edge, then layer the
            // smaller burger in front to keep the composition balanced.
            Positioned(
              left: -width * 0.045,
              bottom: -height * 0.02,
              width: width * 0.66,
              height: height * 0.49,
              child: AnimatedBuilder(
                animation: idlePhase,
                child: AnimatedBuilder(
                  animation: largeBurgerRotation,
                  child: SlideTransition(
                    position: largeBurgerOffset,
                    child: FadeTransition(
                      opacity: largeBurgerOpacity,
                      child: _BurgerAsset(
                        path: largeBurgerAsset,
                        semanticLabel: 'Large triple-patty burger',
                      ),
                    ),
                  ),
                  builder: (context, child) => Transform.rotate(
                    angle: largeBurgerRotation.value,
                    alignment: Alignment.bottomLeft,
                    child: child,
                  ),
                ),
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _idleBob(idlePhase.value, 0)),
                  child: child,
                ),
              ),
            ),
            Positioned(
              left: width * 0.37,
              bottom: -height * 0.015,
              width: width * 0.51,
              height: height * 0.32,
              child: AnimatedBuilder(
                animation: idlePhase,
                child: SlideTransition(
                  position: smallBurgerOffset,
                  child: FadeTransition(
                    opacity: smallBurgerOpacity,
                    child: ScaleTransition(
                      scale: smallBurgerScale,
                      child: _BurgerAsset(
                        path: smallBurgerAsset,
                        semanticLabel: 'Single vegetable burger',
                      ),
                    ),
                  ),
                ),
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _idleBob(idlePhase.value, 1.15)),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  double _idleBob(double phase, double phaseOffset) {
    if (reduceMotion || phase <= 0.40625) {
      return 0;
    }

    final progress = ((phase - 0.40625) / 0.59375).clamp(0.0, 1.0);
    final fadeIn = Curves.easeInOutSine.transform(
      (progress / 0.08).clamp(0.0, 1.0),
    );
    return math.sin(2 * math.pi * progress + phaseOffset) * 6 * fadeIn;
  }
}

class _BurgerAsset extends StatelessWidget {
  const _BurgerAsset({required this.path, required this.semanticLabel});

  final String path;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Image.asset(
        path,
        excludeFromSemantics: true,
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.lunch_dining, color: Colors.white, size: 72),
          );
        },
      ),
    );
  }
}
