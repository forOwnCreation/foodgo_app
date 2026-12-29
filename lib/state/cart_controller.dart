import 'package:get/get.dart';

import '../models/addon_item.dart';
import '../models/food_item.dart';

class CartLineItem {
  CartLineItem({
    required this.item,
    required this.quantity,
    required this.spiceLevel,
    List<AddonItem> addons = const [],
  }) : addons = List.unmodifiable(addons);

  final FoodItem item;
  final int quantity;
  final double spiceLevel;
  final List<AddonItem> addons;

  double get unitPrice =>
      item.price + addons.fold(0, (total, addon) => total + addon.price);

  double get totalPrice => unitPrice * quantity;

  String get spiceLabel => switch (spiceLevel) {
    < 0.34 => 'Mild',
    < 0.67 => 'Medium',
    _ => 'Hot',
  };
}

class CartController extends GetxController {
  final RxList<CartLineItem> _items = <CartLineItem>[].obs;

  List<CartLineItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (count, order) => count + order.quantity);
  double get totalPrice =>
      _items.fold(0, (total, order) => total + order.totalPrice);

  void addOrder({
    required FoodItem item,
    required int quantity,
    required double spiceLevel,
    List<AddonItem> addons = const [],
  }) {
    if (quantity < 1 || quantity > 10) {
      throw RangeError.range(quantity, 1, 10, 'quantity');
    }
    if (spiceLevel < 0 || spiceLevel > 1) {
      throw RangeError.range(spiceLevel, 0, 1, 'spiceLevel');
    }
    _items.add(
      CartLineItem(
        item: item,
        quantity: quantity,
        spiceLevel: spiceLevel,
        addons: addons,
      ),
    );
    update();
  }

  void updateQuantity(int index, int quantity) {
    if (index < 0 || index >= _items.length) {
      return;
    }
    if (quantity < 1 || quantity > 10) {
      throw RangeError.range(quantity, 1, 10, 'quantity');
    }
    final order = _items[index];
    _items[index] = CartLineItem(
      item: order.item,
      quantity: quantity,
      spiceLevel: order.spiceLevel,
      addons: order.addons,
    );
    update();
  }

  void removeOrderAt(int index) {
    if (index < 0 || index >= _items.length) {
      return;
    }
    _items.removeAt(index);
    update();
  }

  void clear() {
    _items.clear();
    update();
  }
}
