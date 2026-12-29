import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/addon_item.dart';

class RealisticBurgerPreview extends StatelessWidget {
  const RealisticBurgerPreview({
    super.key,
    required this.ingredients,
    required this.floatOffset,
    required this.reduceMotion,
  });

  final List<AddonItem> ingredients;
  final Animation<double> floatOffset;
  final bool reduceMotion;

  static const _positions = <Offset>[
    Offset(0.02, 0.24),
    Offset(0.68, 0.35),
    Offset(0.01, 0.53),
    Offset(0.68, 0.62),
    Offset(0.02, 0.77),
    Offset(0.68, 0.82),
    Offset(0.02, 0.39),
    Offset(0.68, 0.48),
    Offset(0.34, 0.13),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        return AnimatedBuilder(
          animation: floatOffset,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, reduceMotion ? 0 : floatOffset.value),
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: width * 0.13,
                right: width * 0.13,
                bottom: height * 0.045,
                child: Container(
                  height: 15,
                  decoration: BoxDecoration(
                    color: const Color(0x26311C18),
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24311C18),
                        blurRadius: 18,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: Image.asset(
                  'assets/images/custom_burger.png',
                  key: const ValueKey('custom-burger-art'),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.lunch_dining_rounded,
                      size: 96,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),
              for (var index = 0; index < ingredients.length; index++)
                _IngredientBadge(
                  key: ValueKey(
                    'preview-ingredient-${ingredients[index].name}',
                  ),
                  ingredient: ingredients[index],
                  position: _positions[index % _positions.length],
                  width: width,
                  height: height,
                  reduceMotion: reduceMotion,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _IngredientBadge extends StatelessWidget {
  const _IngredientBadge({
    super.key,
    required this.ingredient,
    required this.position,
    required this.width,
    required this.height,
    required this.reduceMotion,
  });

  final AddonItem ingredient;
  final Offset position;
  final double width;
  final double height;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final selected = ingredient.isSelected;
    return Positioned(
      left: width * position.dx,
      top: height * position.dy,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          child: AnimatedScale(
            scale: selected ? 1 : 0.55,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.elasticOut,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.vibrantRed.withAlpha(110)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 9,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _ingredientIcon(ingredient.name),
                    color: _ingredientColor(ingredient.name),
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    ingredient.name,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _ingredientIcon(String name) => switch (name.toLowerCase()) {
  'tomato' => Icons.circle,
  'onions' => Icons.blur_circular_rounded,
  'pickles' => Icons.eco_rounded,
  'cheese' => Icons.square_rounded,
  'mushroom' => Icons.spa_rounded,
  'fries' => Icons.fastfood_rounded,
  'coleslaw' => Icons.grass_rounded,
  'salad' => Icons.eco_rounded,
  _ => Icons.circle,
};

Color _ingredientColor(String name) => switch (name.toLowerCase()) {
  'tomato' => const Color(0xFFE4483E),
  'onions' => const Color(0xFFB36B9A),
  'pickles' => const Color(0xFF58A53B),
  'cheese' => const Color(0xFFFFC73B),
  'mushroom' => const Color(0xFF8A6654),
  'fries' => const Color(0xFFE8AE39),
  'coleslaw' => const Color(0xFF75A944),
  'salad' => const Color(0xFF55A24B),
  _ => AppColors.vibrantRed,
};
