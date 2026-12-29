import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../data/food_menu.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/category_selector.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/food_card.dart';
import '../widgets/food_filter_sheet.dart';
import 'customize_burger_screen.dart';
import 'product_details_screen.dart';
import 'profile_screen.dart';

class FoodgoHomeScreen extends StatefulWidget {
  const FoodgoHomeScreen({super.key});

  static const routeName = '/home';
  static const menuItems = FoodMenu.items;

  @override
  State<FoodgoHomeScreen> createState() => _FoodgoHomeScreenState();
}

class _FoodgoHomeScreenState extends State<FoodgoHomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _topRatedOnly = false;
  bool _favoritesOnly = false;
  double _maximumPrice = 20;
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
          final matchesPrice = item.price <= _maximumPrice;
          final matchesFavorite =
              !_favoritesOnly || _favoriteIds.contains(item.id);
          return matchesSearch &&
              matchesCategory &&
              matchesRating &&
              matchesPrice &&
              matchesFavorite;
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

  Future<void> _showFilters() async {
    final selection = await showModalBottomSheet<FoodFilterSelection>(
      context: context,
      useSafeArea: true,
      builder: (context) => FoodFilterSheet(
        initialTopRatedOnly: _topRatedOnly,
        initialMaximumPrice: _maximumPrice,
      ),
    );
    if (!mounted || selection == null) {
      return;
    }
    setState(() {
      _topRatedOnly = selection.topRatedOnly;
      _maximumPrice = selection.maximumPrice;
    });
  }

  void _openProfile() async {
    setState(() => _selectedNavigationIndex = 1);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (context) => const ProfileScreen()),
    );
    if (mounted) {
      setState(() => _selectedNavigationIndex = 0);
    }
  }

  void _onNavigationSelected(int index) {
    if (index == 1) {
      _openProfile();
      return;
    }

    setState(() {
      _selectedNavigationIndex = index;
      if (index == 0) {
        _favoritesOnly = false;
      } else if (index == 3) {
        _favoritesOnly = true;
      }
    });

    switch (index) {
      case 2:
        CartSheet.show(context);
      case 0:
      case 3:
        break;
    }
  }

  void _openProduct(FoodItem item) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailsScreen(item: item),
      ),
    );
  }

  void _openBurgerCustomizer() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => const CustomizeBurgerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;
    final cart = FoodgoCartScope.of(context);
    final hasActiveFilters = _topRatedOnly || _maximumPrice < 20;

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
            elevation: 7,
            shadowColor: const Color(0x50000000),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openBurgerCustomizer,
              child: const Center(
                child: Icon(Icons.add_rounded, color: Colors.white, size: 34),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedNavigationIndex,
        cartItemCount: cart.itemCount,
        onSelected: _onNavigationSelected,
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
                      onTap: _openProfile,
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
                onQueryChanged: (query) {
                  setState(() => _searchQuery = query);
                },
                onFilterPressed: _showFilters,
                filterActive: hasActiveFilters,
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
                      _favoritesOnly
                          ? 'Your favorite burgers'
                          : _topRatedOnly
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
                      query: _searchQuery,
                      favoritesOnly: _favoritesOnly,
                    )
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
                          onPressed: () => _openProduct(item),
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
