import 'package:get/get.dart';

import '../controllers/customize_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/payment_controller.dart';
import '../controllers/product_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/splash_controller.dart';
import '../controllers/support_controller.dart';
import '../screens/cart_screen.dart';
import '../screens/customize_burger_screen.dart';
import '../screens/home_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/product_details_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/support_chat_screen.dart';
import '../state/cart_controller.dart';

class FoodgoInitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CartController>(CartController(), permanent: true);
    Get.lazyPut<SplashController>(SplashController.new);
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
  }
}

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductController>(() => ProductController(Get.arguments));
  }
}

class CustomizeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomizeController>(CustomizeController.new);
  }
}

class PaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaymentController>(PaymentController.new);
  }
}

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(ProfileController.new);
  }
}

class SupportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportController>(SupportController.new);
  }
}

class AppPages {
  const AppPages._();

  static const initial = '/';

  static final pages = <GetPage<void>>[
    GetPage<void>(
      name: '/',
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage<void>(
      name: '/home',
      page: () => const FoodgoHomeScreen(),
      binding: HomeBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 360),
    ),
    GetPage<void>(
      name: '/details',
      page: () => const ProductDetailsScreen(),
      binding: ProductBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 320),
    ),
    GetPage<void>(
      name: '/customize',
      page: () => const CustomizeBurgerScreen(),
      binding: CustomizeBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 360),
    ),
    GetPage<void>(
      name: '/cart',
      page: () => const CartScreen(),
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 360),
    ),
    GetPage<void>(
      name: '/payment',
      page: () => const PaymentScreen(),
      binding: PaymentBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 320),
    ),
    GetPage<void>(
      name: '/profile',
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 360),
    ),
    GetPage<void>(
      name: '/support',
      page: () => const SupportChatScreen(),
      binding: SupportBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 320),
    ),
  ];
}
