import 'package:get/get.dart';

import '../state/cart_controller.dart';

class PaymentController extends GetxController {
  final selectedMethod = 0.obs;
  final saveCard = true.obs;
  final paying = false.obs;
  static const deliveryFee = 1.50;

  CartController get cart => Get.find<CartController>();
  double get subtotal => cart.totalPrice;
  double get tax => double.parse((subtotal * 0.05).toStringAsFixed(2));
  double get total => subtotal + tax + (subtotal == 0 ? 0 : deliveryFee);

  void selectMethod(int value) => selectedMethod.value = value;
  void toggleSaveCard(bool? value) => saveCard.value = value ?? false;
  void beginPayment() => paying.value = true;
}
