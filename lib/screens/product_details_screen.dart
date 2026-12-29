import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../controllers/product_controller.dart';
import '../data/food_menu.dart';
import '../models/food_item.dart';
import '../widgets/portion_counter_widget.dart';
import '../widgets/spicy_slider_widget.dart';

class ProductDetailsScreen extends GetView<ProductController> {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final imageHeight = math.min(
      270.0,
      math.max(190.0, MediaQuery.sizeOf(context).height * 0.31),
    );
    return Obx(() {
      final item = controller.item.value;
      final quantity = controller.quantity.value;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      return Scaffold(
        backgroundColor: AppColors.cardBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            IconButton(
              tooltip: 'Search products',
              onPressed: _openSearch,
              icon: const Icon(Icons.search_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                children: [
                  SizedBox(
                    height: imageHeight,
                    child: Hero(
                      tag: item.imagePath,
                      child: Image.asset(
                        item.imagePath,
                        fit: BoxFit.contain,
                        semanticLabel: item.subtitle,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.lunch_dining_rounded,
                              color: AppColors.secondaryText,
                              size: 84,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryText,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 22,
                    runSpacing: 8,
                    children: [
                      _MetadataLabel(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.ratingStar,
                        text: item.rating.toStringAsFixed(1),
                      ),
                      _MetadataLabel(
                        icon: Icons.schedule_rounded,
                        iconColor: AppColors.vibrantRed,
                        text: '${item.prepTime} min',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    item.description,
                    style: GoogleFonts.poppins(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 25),
                  SpicySliderWidget(
                    value: controller.spiceLevel.value,
                    onChanged: controller.updateSpice,
                  ),
                  const SizedBox(height: 22),
                  PortionCounterWidget(
                    value: quantity,
                    onChanged: controller.updateQuantity,
                    onLimitReached: (message) =>
                        controller.quantityError.value = message,
                  ),
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    child: controller.quantityError.value == null
                        ? const SizedBox(height: 22, key: ValueKey('no-error'))
                        : Padding(
                            key: ValueKey(controller.quantityError.value),
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              controller.quantityError.value!,
                              style: const TextStyle(
                                color: AppColors.vibrantRed,
                                fontSize: 12,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                child: Row(
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 105),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inactiveChip,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Total price',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 10,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                                ),
                            child: Text(
                              _formatPrice(controller.totalPrice),
                              key: ValueKey(quantity),
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: () {
                            if (controller.addToCart()) {
                              final item = controller.item.value;
                              final quantity = controller.quantity.value;
                              Get.back<void>();
                              Get.snackbar(
                                'Added to your order',
                                '${item.subtitle} · $quantity ${quantity == 1 ? 'portion' : 'portions'}',
                                snackPosition: SnackPosition.TOP,
                                duration: const Duration(seconds: 2),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.darkButton,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'ORDER NOW',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _openSearch() async {
    final item = await Get.bottomSheet<FoodItem>(
      const Material(color: Colors.white, child: _ProductSearchSheet()),
      isScrollControlled: true,
      useRootNavigator: true,
    );
    if (item != null) {
      controller.selectItem(item);
    }
  }
}

class _MetadataLabel extends StatelessWidget {
  const _MetadataLabel({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProductSearchSheet extends StatefulWidget {
  const _ProductSearchSheet();

  @override
  State<_ProductSearchSheet> createState() => _ProductSearchSheetState();
}

class _ProductSearchSheetState extends State<_ProductSearchSheet> {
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
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Find a burger',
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
