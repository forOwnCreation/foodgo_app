import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class FoodgoWordmark extends StatelessWidget {
  const FoodgoWordmark({super.key, required this.opacity, required this.scale});

  final Animation<double> opacity;
  final Animation<double> scale;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, -0.18),
      child: FadeTransition(
        opacity: opacity,
        child: ScaleTransition(
          scale: scale,
          child: Semantics(
            header: true,
            child: Text(
              'Foodgo',
              textAlign: TextAlign.center,
              style: GoogleFonts.lobster(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
