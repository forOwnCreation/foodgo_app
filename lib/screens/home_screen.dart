import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../controllers/home_controller.dart';
import '../data/food_menu.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/category_selector.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/food_card.dart';
import '../widgets/food_filter_sheet.dart';

class FoodgoHomeScreen extends GetView<HomeController> {
  const FoodgoHomeScreen({super.key});

  static const routeName = '/home';
  static const menuItems = FoodMenu.items;

  Future<void> _showFilters() async {
    final selection = await Get.bottomSheet<FoodFilterSelection>(
      Material(
        color: Colors.white,
        child: FoodFilterSheet(
          initialTopRatedOnly: controller.topRatedOnly.value,
          initialMaximumPrice: controller.maximumPrice.value,
        ),
      ),
      isScrollControlled: true,
      useRootNavigator: true,
    );
    if (selection == null) return;
    controller.applyFilters(
      topRated: selection.topRatedOnly,
      price: selection.maximumPrice,
    );
  }

  void _onNavigationSelected(int index) {
    controller.selectNavigation(index);
    switch (index) {
      case 1:
        Get.toNamed<void>('/profile');
        break;
      case 2:
        Get.toNamed<void>('/cart');
        break;
      case 0:
      case 3:
        break;
    }
  }

  void _openProduct(FoodItem item) {
    Get.toNamed<void>('/details', arguments: item);
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Obx(() {
      final items = controller.visibleItems;
      final favoriteIds = controller.favoriteIds;
      return Scaffold(
        backgroundColor: AppColors.homeBackground,
        resizeToAvoidBottomInset: false,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Tooltip(
          message: 'Customize your burger',
          child: SizedBox(
            width: 62,
            height: 62,
            child: Material(
              color: AppColors.vibrantRed,
              elevation: 8,
              shadowColor: const Color(0x50000000),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Get.toNamed<void>('/customize'),
                child: const Center(
                  child: Icon(Icons.add_rounded, color: Colors.white, size: 34),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Obx(
          () => CustomBottomNav(
            selectedIndex: controller.selectedNavigationIndex.value,
            cartItemCount: cart.itemCount,
            onSelected: _onNavigationSelected,
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Hero(
                            tag: 'app_logo',
                            child: Material(
                              type: MaterialType.transparency,
                              child: Text(
                                'Foodgo',
                                style: GoogleFonts.lobster(
                                  color: AppColors.primaryText,
                                  fontSize: 30,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Order your favourite burger',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label: 'User profile',
                      button: true,
                      child: InkWell(
                        onTap: () {
                          controller.selectNavigation(1);
                          Get.toNamed<void>('/profile');
                        },
                        customBorder: const CircleBorder(),
                        child: const CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.inactiveChip,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomSearchBar(
                  onQueryChanged: controller.updateSearch,
                  onFilterPressed: _showFilters,
                  filterActive: controller.hasActiveFilters,
                ),
              ),
              const SizedBox(height: 14),
              CategorySelector(
                selectedCategory: controller.selectedCategory.value,
                onCategorySelected: controller.updateCategory,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.favoritesOnly.value
                            ? 'Your favorite burgers'
                            : controller.topRatedOnly.value
                            ? 'Top rated burgers'
                            : 'Popular burgers',
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${items.length} items',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? _EmptySearchResults(
                        query: controller.searchQuery.value,
                        favoritesOnly: controller.favoritesOnly.value,
                      )
                    : AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 280),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.035),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: GridView.builder(
                          key: ValueKey(
                            '${controller.selectedCategory.value}-${controller.favoritesOnly.value}-${controller.searchQuery.value}',
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 260,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return FoodCard(
                              key: ValueKey(item.id),
                              item: item,
                              staggerIndex: index,
                              isFavorite: favoriteIds.contains(item.id),
                              onFavoritePressed: () =>
                                  controller.toggleFavorite(item.id),
                              onPressed: () => _openProduct(item),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _EmptySearchResults extends StatelessWidget {
  const _EmptySearchResults({required this.query, required this.favoritesOnly});

  final String query;
  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    final message = favoritesOnly
        ? 'No favorites yet. Tap the heart on a burger to save it.'
        : query.isEmpty
        ? 'No burgers found'
        : 'No results for "$query"';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              favoritesOnly
                  ? Icons.favorite_border_rounded
                  : Icons.search_off_rounded,
              size: 44,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
