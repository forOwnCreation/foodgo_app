import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../controllers/customize_controller.dart';
import '../data/food_menu.dart';
import '../models/addon_item.dart';
import '../models/food_item.dart';
import '../widgets/addon_option_card.dart';
import '../widgets/portion_counter_widget.dart';
import '../widgets/realistic_burger_preview.dart';
import '../widgets/spicy_slider_widget.dart';

class CustomizeBurgerScreen extends GetView<CustomizeController> {
  const CustomizeBurgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    controller.respectReducedMotion(reduceMotion);
    return Obx(
      () => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primaryText,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: Get.back,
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
                  SliverToBoxAdapter(child: _buildComposition(width)),
                  SliverToBoxAdapter(
                    child: _buildAddonSection(
                      title: 'Toppings',
                      items: controller.toppings
                          .map((item) => item.value)
                          .toList(),
                      isTopping: true,
                      startIndex: 0,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _buildAddonSection(
                      title: 'Side options',
                      items: controller.sides
                          .map((item) => item.value)
                          .toList(),
                      isTopping: false,
                      startIndex: controller.toppings.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
            _buildOrderSummary(context, reduceMotion),
          ],
        ),
      ),
    );
  }

  Widget _buildComposition(double width) {
    final wide = width >= 700;
    final padding = wide ? 32.0 : 20.0;
    final contentWidth = width - padding * 2;
    final compositionHeight = wide ? 430.0 : 330.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, 4, padding, 12),
      child: SizedBox(
        height: compositionHeight,
        child: Row(
          children: [
            SizedBox(
              width: contentWidth * (wide ? 0.44 : 0.42),
              height: compositionHeight,
              child: FadeTransition(
                opacity: controller.entryController,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.88, end: 1).animate(
                    CurvedAnimation(
                      parent: controller.entryController,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: RealisticBurgerPreview(
                    ingredients: controller.toppings
                        .map((item) => item.value)
                        .toList()
                        .followedBy(controller.sides.map((item) => item.value))
                        .toList(),
                    floatOffset: controller.floatOffset,
                    reduceMotion: controller.reduceMotion,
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
          '${controller.baseItem.value.subtitle} · ${_formatPrice(controller.baseItem.value.price)}',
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
          value: controller.spiceLevel.value,
          onChanged: controller.updateSpice,
        ),
        const SizedBox(height: 15),
        PortionCounterWidget(
          value: controller.portions.value,
          onChanged: controller.updatePortions,
          onLimitReached: (message) => controller.quantityError.value = message,
        ),
        if (controller.quantityError.value case final error?) ...[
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
    required int startIndex,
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
              final from = math.min((startIndex + index) * 0.055, 0.56);
              final to = math.min(from + 0.38, 1.0);
              final entry = CurvedAnimation(
                parent: controller.entryController,
                curve: Interval(from, to, curve: Curves.easeOutCubic),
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
                    onToggle: () => controller.toggleAddon(
                      topping: isTopping,
                      name: item.name,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(BuildContext context, bool reduceMotion) {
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
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Text(
                      _formatPrice(controller.totalPrice),
                      key: ValueKey(controller.totalPrice),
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
                  onPressed: () {
                    final total = controller.totalPrice;
                    if (controller.placeOrder()) {
                      Get.offAllNamed<void>('/home');
                      Get.snackbar(
                        'Added to your order',
                        'Custom Burger · \$${total.toStringAsFixed(2)}',
                        snackPosition: SnackPosition.TOP,
                        duration: const Duration(seconds: 2),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.vibrantRed,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: Text(
                    'ORDER NOW',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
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

  Future<void> _searchBaseBurger() async {
    final selected = await Get.bottomSheet<FoodItem>(
      const Material(color: Colors.white, child: _BurgerSearchSheet()),
      isScrollControlled: true,
      useRootNavigator: true,
    );
    if (selected != null) {
      controller.selectBase(selected);
    }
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
        .where(
          (item) =>
              query.isEmpty ||
              '${item.title} ${item.subtitle}'.toLowerCase().contains(query),
        )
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
              child: ListView.separated(
                itemCount: results.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.subtitle),
                    subtitle: Text(item.title),
                    trailing: Text(_formatPrice(item.price)),
                    onTap: () => Get.back<FoodItem>(result: item),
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

String _formatPrice(double value) => '\$${value.toStringAsFixed(2)}';
