import 'package:get/get.dart';

import '../../../core/dependency/injection.dart';
import '../../cart/controller/cart_controller.dart';
import '../controller/favorite_controller.dart';
import '../controller/product_controller.dart';
import '../controller/product_detail_controller.dart';
import '../controller/sync_controller.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductController>(() => sl<ProductController>());
    Get.lazyPut<FavoriteController>(() => sl<FavoriteController>());
    Get.lazyPut<SyncController>(() => sl<SyncController>());
    Get.lazyPut<CartController>(() => sl<CartController>());
  }
}

class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductDetailController>(() => sl<ProductDetailController>());
    if (!Get.isRegistered<FavoriteController>()) {
      Get.lazyPut<FavoriteController>(() => sl<FavoriteController>());
    }
    if (!Get.isRegistered<CartController>()) {
      Get.lazyPut<CartController>(() => sl<CartController>());
    }
  }
}

class FavoritesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FavoriteController>()) {
      Get.lazyPut<FavoriteController>(() => sl<FavoriteController>());
    }
  }
}
