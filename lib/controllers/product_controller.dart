import 'package:get/get.dart';

import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/portion_counter_widget.dart';

class ProductController extends GetxController {
  final Rx<FoodItem> item;
  ProductController(FoodItem item) : item = item.obs;
  final quantity = 1.obs;
  final spiceLevel = 0.25.obs;
  final quantityError = RxnString();

  double get totalPrice => item.value.price * quantity.value;
  void selectItem(FoodItem selected) => item.value = selected;

  void updateQuantity(int value) {
    quantity.value = value;
    quantityError.value = null;
  }

  void updateSpice(double value) => spiceLevel.value = value;

  bool addToCart() {
    if (quantity.value < PortionCounterWidget.minimumQuantity) {
      quantityError.value = 'Minimum order quantity is 1';
      return false;
    }
    if (quantity.value > PortionCounterWidget.maximumQuantity) {
      quantityError.value = 'Maximum 10 portions allowed per order';
      return false;
    }
    Get.find<CartController>().addOrder(
      item: item.value,
      quantity: quantity.value,
      spiceLevel: spiceLevel.value,
    );
    return true;
  }
}
