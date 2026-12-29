import 'dart:async';

import 'package:get/get.dart';

class SplashController extends GetxController {
  Timer? _navigationTimer;

  @override
  void onReady() {
    super.onReady();
    if (Get.currentRoute != '/') return;
    _navigationTimer = Timer(
      const Duration(milliseconds: 3200),
      navigateToHome,
    );
  }

  void navigateToHome() {
    if (Get.currentRoute != '/home') {
      Get.offNamed<void>('/home');
    }
  }

  @override
  void onClose() {
    _navigationTimer?.cancel();
    super.onClose();
  }
}
