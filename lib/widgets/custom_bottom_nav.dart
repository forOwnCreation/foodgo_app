import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.cartItemCount,
    required this.onSelected,
  });

  final int selectedIndex;
  final int cartItemCount;
  final ValueChanged<int> onSelected;

  static const _items = [
    (label: 'Home', icon: Icons.home_rounded),
    (label: 'Profile', icon: Icons.person_outline_rounded),
    (label: 'Cart', icon: Icons.shopping_bag_outlined),
    (label: 'Favorites', icon: Icons.favorite_border_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      // The wide circular notch reserves space for the centered add button.
      child: BottomAppBar(
        height: 76,
        color: AppColors.vibrantRed,
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _navButton(0),
              _navButton(1),
              const SizedBox(width: 72),
              _navButton(2),
              _navButton(3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navButton(int index) {
    final item = _items[index];
    final selected = selectedIndex == index;
    final semanticLabel = index == 2 && cartItemCount > 0
        ? 'Cart, $cartItemCount ${cartItemCount == 1 ? 'item' : 'items'}'
        : index == 2
        ? 'Cart, empty'
        : item.label;

    return Expanded(
      child: IconButton(
        tooltip: semanticLabel,
        onPressed: () => onSelected(index),
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            index == 2 ? _cartIcon(item.icon) : Icon(item.icon),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartIcon(IconData icon) {
    return Semantics(
      label: 'Cart, $cartItemCount ${cartItemCount == 1 ? 'item' : 'items'}',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          if (cartItemCount > 0)
            Positioned(
              right: -12,
              top: -10,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  cartItemCount > 99 ? '99+' : '$cartItemCount',
                  style: const TextStyle(
                    color: AppColors.vibrantRed,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
