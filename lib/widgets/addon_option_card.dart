import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/addon_item.dart';

class AddonOptionCard extends StatelessWidget {
  const AddonOptionCard({
    super.key,
    required this.item,
    required this.onToggle,
  });

  final AddonItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      container: true,
      label:
          '${item.name}, \$${item.price.toStringAsFixed(2)}'
          '${item.isSelected ? ', selected' : ''}',
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        width: 142,
        height: 174,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: item.isSelected
                ? AppColors.vibrantRed.withAlpha(150)
                : Colors.transparent,
            width: item.isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x1B000000),
              blurRadius: item.isSelected ? 19 : 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  color: Colors.white,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    item.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.lunch_dining_rounded,
                      color: AppColors.secondaryText,
                      size: 56,
                    ),
                  ),
                ),
              ),
              Container(
                height: 58,
                padding: const EdgeInsets.only(left: 12, right: 9),
                color: const Color(0xFF3A2D2D),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: item.isSelected
                          ? 'Remove ${item.name}'
                          : 'Add ${item.name}',
                      onPressed: onToggle,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.vibrantRed,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(34, 34),
                        maximumSize: const Size(34, 34),
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      icon: AnimatedSwitcher(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          item.isSelected ? Icons.check_rounded : Icons.add,
                          key: ValueKey(item.isSelected),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
