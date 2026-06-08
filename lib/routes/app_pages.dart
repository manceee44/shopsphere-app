import 'package:get/get.dart';

import '../features/auth/views/login_screen.dart';
import '../features/auth/views/splash_screen.dart';
import '../features/cart/views/cart_screen.dart';
import '../features/products/bindings/product_binding.dart';
import '../features/products/views/dashboard/main_dashboard_screen.dart';
import '../features/products/views/favorites/favorites_screen.dart';
import '../features/products/views/product_detail/product_detail_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainDashboardScreen(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
      binding: ProductDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.favorites,
      page: () => const FavoritesScreen(),
      binding: FavoritesBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartScreen(),
      binding: ProductBinding(),
    ),
  ];
}
