import 'package:get/get.dart';

import '../data/food_menu.dart';
import '../models/food_item.dart';

class HomeController extends GetxController {
  final searchQuery = ''.obs;
  final selectedCategory = 'All'.obs;
  final topRatedOnly = false.obs;
  final favoritesOnly = false.obs;
  final maximumPrice = 20.0.obs;
  final selectedNavigationIndex = 0.obs;
  final favoriteIds = <String>{}.obs;

  List<FoodItem> get visibleItems {
    final query = searchQuery.value.trim().toLowerCase();
    return FoodMenu.items
        .where((item) {
          final matchesSearch =
              query.isEmpty ||
              '${item.title} ${item.subtitle}'.toLowerCase().contains(query);
          final matchesCategory =
              selectedCategory.value == 'All' ||
              item.category == selectedCategory.value;
          final matchesRating = !topRatedOnly.value || item.rating >= 4.8;
          final matchesPrice = item.price <= maximumPrice.value;
          final matchesFavorite =
              !favoritesOnly.value || favoriteIds.contains(item.id);
          return matchesSearch &&
              matchesCategory &&
              matchesRating &&
              matchesPrice &&
              matchesFavorite;
        })
        .toList(growable: false);
  }

  bool get hasActiveFilters => topRatedOnly.value || maximumPrice.value < 20;

  void updateSearch(String value) => searchQuery.value = value;
  void updateCategory(String value) => selectedCategory.value = value;

  void toggleFavorite(String itemId) {
    if (!favoriteIds.add(itemId)) {
      favoriteIds.remove(itemId);
      Get.snackbar(
        'Removed from favorites',
        'You can add it again any time.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Added to favorites',
        'Saved to your favorite burgers.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void applyFilters({required bool topRated, required double price}) {
    topRatedOnly.value = topRated;
    maximumPrice.value = price;
  }

  void selectNavigation(int index) {
    selectedNavigationIndex.value = index;
    if (index == 0) {
      favoritesOnly.value = false;
    } else if (index == 3) {
      favoritesOnly.value = true;
    }
  }
}
