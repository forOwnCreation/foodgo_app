import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    (label: 'Home', icon: Icons.home_rounded),
    (label: 'Favorites', icon: Icons.favorite_border_rounded),
    (label: 'Orders', icon: Icons.receipt_long_rounded),
    (label: 'Profile', icon: Icons.person_outline_rounded),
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

    return Expanded(
      child: IconButton(
        tooltip: item.label,
        onPressed: () => onSelected(index),
        style: IconButton.styleFrom(
          backgroundColor: selected
              ? const Color(0x33FFFFFF)
              : Colors.transparent,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
        ),
        icon: Icon(item.icon),
      ),
    );
  }
}
