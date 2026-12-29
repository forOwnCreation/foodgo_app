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
    return BottomAppBar(
      height: 70,
      color: AppColors.vibrantRed,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            _navButton(0),
            _navButton(1),
            const SizedBox(width: 56),
            _navButton(2),
            _navButton(3),
          ],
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
          backgroundColor: selected
              ? const Color(0x33FFFFFF)
              : Colors.transparent,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
        ),
        icon: index == 2 ? _cartIcon(item.icon) : Icon(item.icon),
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
