import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../data/addon_menu.dart';
import '../data/food_menu.dart';
import '../models/addon_item.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/addon_option_card.dart';
import '../widgets/portion_counter_widget.dart';
import '../widgets/realistic_burger_preview.dart';
import '../widgets/spicy_slider_widget.dart';

class CustomizeBurgerScreen extends StatefulWidget {
  const CustomizeBurgerScreen({super.key});

  @override
  State<CustomizeBurgerScreen> createState() => _CustomizeBurgerScreenState();
}

class _CustomizeBurgerScreenState extends State<CustomizeBurgerScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;
  late final List<AddonItem> _toppings = List.of(AddonMenu.toppings);
  late final List<AddonItem> _sides = List.of(AddonMenu.sides);
  FoodItem _baseItem = FoodMenu.items.first;
  int _portions = 1;
  double _spiceLevel = 0.4;
  String? _quantityError;
  bool _reduceMotion = false;

  List<AddonItem> get _selectedAddons => [
    ..._toppings.where((item) => item.isSelected),
    ..._sides.where((item) => item.isSelected),
  ];

  // Price is the base burger plus each chosen addon, multiplied by portions.
  double get _unitPrice =>
      _baseItem.price +
      _selectedAddons.fold(0, (total, addon) => total + addon.price);
  double get _totalPrice => _unitPrice * _portions;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _floatOffset = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_reduceMotion) {
      _reduceMotion = true;
      _entryController.value = 1;
      _floatController.stop();
      _floatController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _toggleAddon({required bool topping, required String name}) {
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      final options = topping ? _toppings : _sides;
      final index = options.indexWhere((item) => item.name == name);
      if (index < 0) {
        return;
      }
      options[index] = options[index].copyWith(
        isSelected: !options[index].isSelected,
      );
    });
  }

  void _updatePortions(int portions) {
    setState(() {
      _portions = portions;
      _quantityError = null;
    });
  }

  Future<void> _searchBaseBurger() async {
    final selected = await showModalBottomSheet<FoodItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _BurgerSearchSheet(),
    );
    if (!mounted || selected == null) {
      return;
    }
    setState(() => _baseItem = selected);
  }

  void _placeOrder() {
    if (_portions < PortionCounterWidget.minimumQuantity) {
      setState(() => _quantityError = 'Minimum order quantity is 1');
      return;
    }
    if (_portions > PortionCounterWidget.maximumQuantity) {
      setState(() => _quantityError = 'Maximum 10 portions allowed per order');
      return;
    }

    final addons = List<AddonItem>.unmodifiable(_selectedAddons);
    final configuredItem = FoodItem(
      id: 'custom-${_baseItem.id}-${addons.map((addon) => addon.name).join('-')}',
      title: 'Custom Burger',
      subtitle: 'Build Your Burger',
      rating: _baseItem.rating,
      category: 'Custom',
      imagePath: _baseItem.imagePath,
      price: _baseItem.price,
      prepTime: _baseItem.prepTime,
      description: addons.isEmpty
          ? 'Custom burger based on ${_baseItem.subtitle}.'
          : 'Custom burger based on ${_baseItem.subtitle} with '
                '${addons.map((addon) => addon.name.toLowerCase()).join(', ')}.',
    );

    FoodgoCartScope.of(context).addOrder(
      item: configuredItem,
      quantity: _portions,
      spiceLevel: _spiceLevel,
      addons: addons,
    );

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.spiceMild,
          size: 38,
        ),
        title: const Text('Added to your order'),
        content: Text(
          'Custom Burger · $_portions ${_portions == 1 ? 'portion' : 'portions'} · '
          '${_spiceLabel(_spiceLevel)} spice\n'
          '${addons.isEmpty ? 'No extras selected' : addons.map((addon) => addon.name).join(', ')}\n'
          'Total: ${_formatPrice(_totalPrice)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CONTINUE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Search burgers',
            onPressed: _searchBaseBurger,
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildComposition(width, width >= 700),
                ),
                SliverToBoxAdapter(
                  child: _buildAddonSection(
                    title: 'Toppings',
                    items: _toppings,
                    isTopping: true,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildAddonSection(
                    title: 'Side options',
                    items: _sides,
                    isTopping: false,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          _buildOrderSummary(context),
        ],
      ),
    );
  }

  Widget _buildComposition(double width, bool wideLayout) {
    final sidePadding = wideLayout ? 32.0 : 20.0;
    final contentWidth = width - sidePadding * 2;
    final illustrationWidth = contentWidth * (wideLayout ? 0.44 : 0.42);
    final compositionHeight = wideLayout ? 430.0 : 330.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(sidePadding, 4, sidePadding, 12),
      child: SizedBox(
        height: compositionHeight,
        child: Row(
          children: [
            SizedBox(
              width: illustrationWidth,
              height: compositionHeight,
              child: FadeTransition(
                opacity: _entryController,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.88, end: 1).animate(
                    CurvedAnimation(
                      parent: _entryController,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: RealisticBurgerPreview(
                    ingredients: [..._toppings, ..._sides],
                    floatOffset: _floatOffset,
                    reduceMotion: _reduceMotion,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildControls()),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Customize',
          style: GoogleFonts.poppins(
            color: AppColors.primaryText,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Your Burger to Your Tastes. Ultimate Experience',
          style: GoogleFonts.poppins(
            color: AppColors.primaryText,
            fontSize: 11,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '${_baseItem.subtitle} · ${_formatPrice(_baseItem.price)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 18),
        SpicySliderWidget(
          title: 'Spicy',
          value: _spiceLevel,
          onChanged: (value) => setState(() => _spiceLevel = value),
        ),
        const SizedBox(height: 15),
        PortionCounterWidget(
          value: _portions,
          onChanged: _updatePortions,
          onLimitReached: (message) {
            setState(() => _quantityError = message);
          },
        ),
        if (_quantityError case final error?) ...[
          const SizedBox(height: 5),
          Text(
            error,
            style: const TextStyle(color: AppColors.vibrantRed, fontSize: 11),
          ),
        ],
      ],
    );
  }

  Widget _buildAddonSection({
    required String title,
    required List<AddonItem> items,
    required bool isTopping,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 13),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              color: AppColors.primaryText,
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 184,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final item = items[index];
              final entryIndex = (isTopping ? 0 : _toppings.length) + index;
              final intervalStart = math.min(entryIndex * 0.055, 0.56);
              final intervalEnd = math.min(intervalStart + 0.38, 1.0);
              final entry = CurvedAnimation(
                parent: _entryController,
                curve: Interval(
                  intervalStart,
                  intervalEnd,
                  curve: Curves.easeOutCubic,
                ),
              );
              return FadeTransition(
                opacity: entry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.16),
                    end: Offset.zero,
                  ).animate(entry),
                  child: AddonOptionCard(
                    key: ValueKey(
                      '${isTopping ? 'topping' : 'side'}-${item.name}',
                    ),
                    item: item,
                    onToggle: () =>
                        _toggleAddon(topping: isTopping, name: item.name),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryText,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Text(
                      _formatPrice(_totalPrice),
                      key: ValueKey(_totalPrice),
                      style: GoogleFonts.poppins(
                        color: AppColors.primaryText,
                        fontSize: 29,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 64,
                child: FilledButton(
                  onPressed: _placeOrder,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.vibrantRed,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    'ORDER NOW',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomBurgerIllustration extends StatelessWidget {
  const CustomBurgerIllustration({
    super.key,
    required this.floatOffset,
    required this.reduceMotion,
  });

  final Animation<double> floatOffset;
  final bool reduceMotion;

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
                left: width * 0.16,
                top: height * 0.08,
                width: width * 0.68,
                height: height * 0.14,
                child: _topBun(),
              ),
              Positioned(
                left: width * 0.28,
                top: height * 0.28,
                width: width * 0.46,
                height: height * 0.055,
                child: _burgerLayer(
                  color: const Color(0xFFF7F1E8),
                  radius: 40,
                  child: const Icon(
                    Icons.circle_outlined,
                    color: Color(0xFFD8B8B8),
                    size: 19,
                  ),
                ),
              ),
              Positioned(
                left: width * 0.22,
                top: height * 0.39,
                width: width * 0.58,
                height: height * 0.065,
                child: _burgerLayer(color: const Color(0xFFE55242), radius: 26),
              ),
              Positioned(
                left: width * 0.2,
                top: height * 0.52,
                width: width * 0.6,
                height: height * 0.08,
                child: Transform.rotate(
                  angle: -0.07,
                  child: _burgerLayer(
                    color: const Color(0xFFF4C943),
                    radius: 8,
                  ),
                ),
              ),
              Positioned(
                left: width * 0.22,
                top: height * 0.66,
                width: width * 0.58,
                height: height * 0.085,
                child: _burgerLayer(color: const Color(0xFF70412E), radius: 20),
              ),
              Positioned(
                left: width * 0.2,
                top: height * 0.81,
                width: width * 0.6,
                height: height * 0.055,
                child: _burgerLayer(color: const Color(0xFF74A83E), radius: 30),
              ),
              Positioned(
                left: width * 0.17,
                top: height * 0.89,
                width: width * 0.66,
                height: height * 0.095,
                child: _burgerLayer(
                  color: const Color(0xFFE9A24E),
                  radius: 45,
                  topRounded: false,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _topBun() {
    return Stack(
      alignment: Alignment.center,
      children: [
        _burgerLayer(
          color: const Color(0xFFE9A04A),
          radius: 90,
          topRounded: true,
        ),
        Positioned(
          top: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              4,
              (index) => Container(
                width: 5,
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5A0),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _burgerLayer({
    required Color color,
    required double radius,
    Widget? child,
    bool topRounded = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(topRounded ? radius : 12),
          bottom: Radius.circular(topRounded ? 12 : radius),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 9,
            offset: Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _BurgerSearchSheet extends StatefulWidget {
  const _BurgerSearchSheet();

  @override
  State<_BurgerSearchSheet> createState() => _BurgerSearchSheetState();
}

class _BurgerSearchSheetState extends State<_BurgerSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final results = FoodMenu.items
        .where((item) {
          return query.isEmpty ||
              '${item.title} ${item.subtitle}'.toLowerCase().contains(query);
        })
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.64,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a base burger',
              style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search menu',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.searchBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Text(
                        'No matching burgers',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    )
                  : ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.subtitle),
                          subtitle: Text(item.title),
                          trailing: Text(_formatPrice(item.price)),
                          onTap: () => Navigator.of(context).pop(item),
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

String _spiceLabel(double value) => value < 0.34
    ? 'Mild'
    : value < 0.67
    ? 'Medium'
    : 'Hot';

String _formatPrice(double value) => '\$${value.toStringAsFixed(2)}';
