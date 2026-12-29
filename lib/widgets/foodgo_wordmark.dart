import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class FoodgoWordmark extends StatelessWidget {
  const FoodgoWordmark({
    super.key,
    required this.opacity,
    required this.scale,
    required this.shimmer,
  });

  final Animation<double> opacity;
  final Animation<double> scale;
  final Animation<double> shimmer;

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.lobster(
      color: Colors.white,
      fontSize: 64,
      fontWeight: FontWeight.w400,
      height: 1.15,
      shadows: [
        Shadow(
          color: Colors.black.withAlpha(40),
          blurRadius: 18,
          offset: const Offset(0, 4),
        ),
      ],
    );

    return Align(
      alignment: const Alignment(0, -0.18),
      child: FadeTransition(
        opacity: opacity,
        child: ScaleTransition(
          scale: scale,
          child: Semantics(
            header: true,
            child: Hero(
              tag: 'app_logo',
              child: Material(
                type: MaterialType.transparency,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text('Foodgo', textAlign: TextAlign.center, style: style),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: shimmer,
                        builder: (context, child) {
                          final progress = shimmer.value;
                          if (progress <= 0 || progress >= 1) {
                            return const SizedBox.shrink();
                          }

                          final start = -1.6 + progress * 3.2;
                          return ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (bounds) => LinearGradient(
                              begin: Alignment(start, -1.2),
                              end: Alignment(start + 0.8, 1.2),
                              colors: [
                                Colors.white.withAlpha(0),
                                Colors.white.withAlpha(0),
                                Colors.white.withAlpha(225),
                                Colors.white.withAlpha(0),
                                Colors.white.withAlpha(0),
                              ],
                              stops: const [0, 0.34, 0.5, 0.66, 1],
                            ).createShader(bounds),
                            child: ExcludeSemantics(
                              child: Text(
                                'Foodgo',
                                textAlign: TextAlign.center,
                                style: style,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
