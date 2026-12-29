import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter/animation.dart';

import '../data/addon_menu.dart';
import '../data/food_menu.dart';
import '../models/addon_item.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/portion_counter_widget.dart';

class CustomizeController extends GetxController
    with GetTickerProviderStateMixin {
  late final AnimationController entryController;
  late final AnimationController floatController;
  late final Animation<double> floatOffset;
  bool reduceMotion = false;

  final toppings = AddonMenu.toppings.map((item) => item.obs).toList().obs;
  final sides = AddonMenu.sides.map((item) => item.obs).toList().obs;
  final baseItem = FoodMenu.items.first.obs;
  final portions = 1.obs;
  final spiceLevel = 0.4.obs;
  final quantityError = RxnString();

  @override
  void onInit() {
    super.onInit();
    entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    floatOffset = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: floatController, curve: Curves.easeInOutSine),
    );
  }

  List<AddonItem> get selectedAddons => [
    ...toppings.map((item) => item.value).where((item) => item.isSelected),
    ...sides.map((item) => item.value).where((item) => item.isSelected),
  ];

  double get unitPrice =>
      baseItem.value.price +
      selectedAddons.fold(0, (total, addon) => total + addon.price);
  double get totalPrice => unitPrice * portions.value;

  void toggleAddon({required bool topping, required String name}) {
    HapticFeedback.lightImpact();
    final options = topping ? toppings : sides;
    final index = options.indexWhere((item) => item.value.name == name);
    if (index == -1) return;
    options[index].value = options[index].value.copyWith(
      isSelected: !options[index].value.isSelected,
    );
    options.refresh();
  }

  void updatePortions(int value) {
    portions.value = value;
    quantityError.value = null;
  }

  void updateSpice(double value) => spiceLevel.value = value;
  void selectBase(FoodItem item) => baseItem.value = item;

  void respectReducedMotion(bool disabled) {
    if (!disabled || reduceMotion) return;
    reduceMotion = true;
    entryController.value = 1;
    floatController.stop();
    floatController.value = 0.5;
  }

  bool placeOrder() {
    if (portions.value < PortionCounterWidget.minimumQuantity) {
      quantityError.value = 'Minimum order quantity is 1';
      return false;
    }
    if (portions.value > PortionCounterWidget.maximumQuantity) {
      quantityError.value = 'Maximum 10 portions allowed per order';
      return false;
    }
    final addons = List<AddonItem>.unmodifiable(selectedAddons);
    final base = baseItem.value;
    final configuredItem = FoodItem(
      id: 'custom-${base.id}-${addons.map((addon) => addon.name).join('-')}',
      title: 'Custom Burger',
      subtitle: 'Build Your Burger',
      rating: base.rating,
      category: 'Custom',
      imagePath: base.imagePath,
      price: base.price,
      prepTime: base.prepTime,
      description: addons.isEmpty
          ? 'Custom burger based on ${base.subtitle}.'
          : 'Custom burger based on ${base.subtitle} with '
                '${addons.map((addon) => addon.name.toLowerCase()).join(', ')}.',
    );
    Get.find<CartController>().addOrder(
      item: configuredItem,
      quantity: portions.value,
      spiceLevel: spiceLevel.value,
      addons: addons,
    );
    return true;
  }

  List<FoodItem> get searchItems => FoodMenu.items;

  @override
  void onClose() {
    entryController.dispose();
    floatController.dispose();
    super.onClose();
  }
}
