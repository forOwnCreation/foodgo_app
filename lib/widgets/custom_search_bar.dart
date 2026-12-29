import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class CustomSearchBar extends StatelessWidget {
  const CustomSearchBar({
    super.key,
    required this.onQueryChanged,
    required this.onFilterPressed,
    required this.filterActive,
  });

  final ValueChanged<String> onQueryChanged;
  final VoidCallback onFilterPressed;
  final bool filterActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Icon(Icons.search_rounded, color: AppColors.secondaryText),
          ),
          Expanded(
            child: TextField(
              onChanged: onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search burgers',
                hintStyle: TextStyle(color: AppColors.secondaryText),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: IconButton(
              tooltip: filterActive ? 'Show all ratings' : 'Show top rated',
              onPressed: onFilterPressed,
              style: IconButton.styleFrom(
                backgroundColor: filterActive
                    ? AppColors.vibrantRed
                    : AppColors.cardBackground,
                foregroundColor: filterActive
                    ? Colors.white
                    : AppColors.primaryText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
