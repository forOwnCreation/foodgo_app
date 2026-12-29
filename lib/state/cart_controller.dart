import 'package:material_ui/material_ui.dart';

import '../models/addon_item.dart';
import '../models/food_item.dart';

@immutable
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

  String get spiceLabel {
    if (spiceLevel < 0.34) {
      return 'Mild';
    }
    if (spiceLevel < 0.67) {
      return 'Medium';
    }
    return 'Hot';
  }
}

class FoodgoCartController extends ChangeNotifier {
  final List<CartLineItem> _items = [];

  List<CartLineItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (count, order) => count + order.quantity);

  // Calculate the badge and checkout total from line-item quantities.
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
    notifyListeners();
  }

  void removeOrderAt(int index) {
    if (index < 0 || index >= _items.length) {
      return;
    }
    _items.removeAt(index);
    notifyListeners();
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
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) {
      return;
    }
    _items.clear();
    notifyListeners();
  }
}

class FoodgoCartScope extends InheritedNotifier<FoodgoCartController> {
  const FoodgoCartScope({
    super.key,
    required FoodgoCartController controller,
    required super.child,
  }) : super(notifier: controller);

  static FoodgoCartController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FoodgoCartScope>();
    if (scope == null || scope.notifier == null) {
      throw FlutterError('FoodgoCartScope is missing above this context.');
    }
    return scope.notifier!;
  }
}
