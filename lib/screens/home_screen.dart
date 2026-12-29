import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/food_item.dart';
import '../widgets/category_selector.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/food_card.dart';

class FoodgoHomeScreen extends StatefulWidget {
  const FoodgoHomeScreen({super.key});

  static const routeName = '/home';

  static const menuItems = <FoodItem>[
    FoodItem(
      id: 'burger1',
      title: 'Cheeseburger',
      subtitle: "Wendy's Burger",
      rating: 4.9,
      category: 'Beef',
      imageAsset: 'assets/images/burger1.png',
    ),
    FoodItem(
      id: 'burger2',
      title: 'Hamburger',
      subtitle: 'Veggie Burger',
      rating: 4.8,
      category: 'Vegetarian',
      imageAsset: 'assets/images/burger2.png',
    ),
    FoodItem(
      id: 'burger3',
      title: 'Hamburger',
      subtitle: 'Chicken Burger',
      rating: 4.6,
      category: 'Chicken',
      imageAsset: 'assets/images/burger3.png',
    ),
    FoodItem(
      id: 'burger4',
      title: 'Hamburger',
      subtitle: 'Fried Chicken Burger',
      rating: 4.5,
      category: 'Chicken',
      imageAsset: 'assets/images/burger4.png',
    ),
  ];

  @override
  State<FoodgoHomeScreen> createState() => _FoodgoHomeScreenState();
}

class _FoodgoHomeScreenState extends State<FoodgoHomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _topRatedOnly = false;
  int _selectedNavigationIndex = 0;
  final Set<String> _favoriteIds = {};

  List<FoodItem> get _visibleItems {
    final query = _searchQuery.trim().toLowerCase();
    return FoodgoHomeScreen.menuItems
        .where((item) {
          final matchesSearch =
              query.isEmpty ||
              '${item.title} ${item.subtitle}'.toLowerCase().contains(query);
          final matchesCategory =
              _selectedCategory == 'All' || item.category == _selectedCategory;
          final matchesRating = !_topRatedOnly || item.rating >= 4.8;
          return matchesSearch && matchesCategory && matchesRating;
        })
        .toList(growable: false);
  }

  void _toggleFavorite(String itemId) {
    setState(() {
      if (!_favoriteIds.add(itemId)) {
        _favoriteIds.remove(itemId);
      }
    });
  }

  void _showCartStatus() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Your cart is empty.')));
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;

    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _showCartStatus,
        tooltip: 'Shopping cart',
        backgroundColor: AppColors.cardBackground,
        foregroundColor: AppColors.vibrantRed,
        elevation: 5,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedNavigationIndex,
        onSelected: (index) {
          setState(() => _selectedNavigationIndex = index);
        },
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
                        Text(
                          'Foodgo',
                          style: GoogleFonts.lobster(
                            color: AppColors.primaryText,
                            fontSize: 30,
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
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.inactiveChip,
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomSearchBar(
                onQueryChanged: (query) {
                  setState(() => _searchQuery = query);
                },
                onFilterPressed: () {
                  setState(() => _topRatedOnly = !_topRatedOnly);
                },
                filterActive: _topRatedOnly,
              ),
            ),
            const SizedBox(height: 14),
            CategorySelector(
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() => _selectedCategory = category);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _topRatedOnly ? 'Top rated burgers' : 'Popular burgers',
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
                  ? _EmptySearchResults(query: _searchQuery)
                  : GridView.builder(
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
                          isFavorite: _favoriteIds.contains(item.id),
                          onFavoritePressed: () => _toggleFavorite(item.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchResults extends StatelessWidget {
  const _EmptySearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 44,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 10),
            Text(
              query.isEmpty ? 'No burgers found' : 'No results for "$query"',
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
