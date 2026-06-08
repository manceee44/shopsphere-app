import 'package:get/get.dart';

import '../datasource/local_datasource.dart';
import '../model/product_model.dart';
import '../../../core/utils/app_logger.dart';

class FavoriteController extends GetxController {
  final LocalDataSource _localDataSource;

  FavoriteController(this._localDataSource);

  final RxList<int> favoriteIds = <int>[].obs;
  final RxList<ProductModel> favoriteProducts = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    try {
      final ids = await _localDataSource.getFavoriteIds();
      favoriteIds.assignAll(ids);

      final products = <ProductModel>[];
      for (final id in ids) {
        final product = await _localDataSource.getProductById(id);
        if (product != null) {
          products.add(product);
        }
      }
      favoriteProducts.assignAll(products);
    } catch (e) {
      AppLogger.error('Failed to load favorites', e);
    } finally {
      isLoading.value = false;
    }
  }

  bool isFavorite(int productId) => favoriteIds.contains(productId);

  Future<void> toggleFavorite(int productId) async {
    if (isFavorite(productId)) {
      await removeFavorite(productId);
    } else {
      await addFavorite(productId);
    }
  }

  Future<void> addFavorite(int productId) async {
    if (favoriteIds.contains(productId)) return;

    await _localDataSource.addFavorite(productId);
    favoriteIds.add(productId);

    final product = await _localDataSource.getProductById(productId);
    if (product != null && !favoriteProducts.any((p) => p.id == productId)) {
      favoriteProducts.add(product);
    }
  }

  Future<void> removeFavorite(int productId) async {
    await _localDataSource.removeFavorite(productId);
    favoriteIds.remove(productId);
    favoriteProducts.removeWhere((p) => p.id == productId);
  }

  void refreshFavoriteProduct(ProductModel updated) {
    final index = favoriteProducts.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      favoriteProducts[index] = updated;
    }
  }
}
