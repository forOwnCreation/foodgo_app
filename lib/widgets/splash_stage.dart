import 'package:material_ui/material_ui.dart';

import 'animated_burger_artwork.dart';
import 'foodgo_wordmark.dart';

class SplashStage extends StatelessWidget {
  const SplashStage({
    super.key,
    required this.logoOpacity,
    required this.logoScale,
    required this.largeBurgerOffset,
    required this.largeBurgerOpacity,
    required this.smallBurgerOffset,
    required this.smallBurgerOpacity,
    required this.smallBurgerScale,
  });

  static const _pink = Color(0xFFFF8290);
  static const _red = Color(0xFFF51535);

  final Animation<double> logoOpacity;
  final Animation<double> logoScale;
  final Animation<Offset> largeBurgerOffset;
  final Animation<double> largeBurgerOpacity;
  final Animation<Offset> smallBurgerOffset;
  final Animation<double> smallBurgerOpacity;
  final Animation<double> smallBurgerScale;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_pink, _red],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final reduceMotion = MediaQuery.of(context).disableAnimations;
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                FoodgoWordmark(
                  opacity: reduceMotion
                      ? const AlwaysStoppedAnimation(1)
                      : logoOpacity,
                  scale: reduceMotion
                      ? const AlwaysStoppedAnimation(1)
                      : logoScale,
                ),
                Positioned(
                  left: 0,
                  bottom: -1,
                  width: width * 0.53,
                  height: height * 0.30,
                  child: AnimatedBurgerArtwork(
                    key: const ValueKey('large-burger'),
                    asset: 'assets/images/burger-stack.png',
                    offset: largeBurgerOffset,
                    opacity: reduceMotion
                        ? const AlwaysStoppedAnimation(1)
                        : largeBurgerOpacity,
                    semanticLabel: 'A stacked burger with greens and tomato',
                    alignment: Alignment.bottomLeft,
                  ),
                ),
                Positioned(
                  left: width * 0.38,
                  bottom: -1,
                  width: width * 0.46,
                  height: height * 0.21,
                  child: AnimatedBurgerArtwork(
                    key: const ValueKey('small-burger'),
                    asset: 'assets/images/burger-classic.png',
                    offset: smallBurgerOffset,
                    opacity: reduceMotion
                        ? const AlwaysStoppedAnimation(1)
                        : smallBurgerOpacity,
                    scale: reduceMotion
                        ? const AlwaysStoppedAnimation(1)
                        : smallBurgerScale,
                    semanticLabel: 'A classic cheeseburger',
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
