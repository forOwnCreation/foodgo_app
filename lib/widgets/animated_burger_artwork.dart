import 'package:material_ui/material_ui.dart';

class AnimatedBurgerArtwork extends StatelessWidget {
  const AnimatedBurgerArtwork({
    super.key,
    required this.asset,
    required this.offset,
    required this.opacity,
    required this.semanticLabel,
    required this.alignment,
    this.scale,
  });

  final String asset;
  final Animation<Offset> offset;
  final Animation<double> opacity;
  final Animation<double>? scale;
  final String semanticLabel;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget artwork = SlideTransition(
      position: offset,
      child: FadeTransition(
        opacity: opacity,
        child: Image.asset(
          asset,
          semanticLabel: semanticLabel,
          fit: BoxFit.contain,
          alignment: alignment,
          filterQuality: FilterQuality.high,
        ),
      ),
    );

    if (scale case final animation?) {
      artwork = ScaleTransition(
        scale: animation,
        alignment: Alignment.bottomCenter,
        child: artwork,
      );
    }

    return ExcludeSemantics(child: artwork);
  }
}
