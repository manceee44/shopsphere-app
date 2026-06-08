import '../../../core/services/hive_service.dart';
import '../../../core/utils/app_exception.dart';
import '../model/pending_update_model.dart';
import '../model/product_model.dart';

abstract class LocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> saveProducts(List<ProductModel> products);
  Future<void> saveProduct(ProductModel product);
  Future<ProductModel?> getProductById(int id);
  Future<List<int>> getFavoriteIds();
  Future<void> addFavorite(int productId);
  Future<void> removeFavorite(int productId);
  Future<bool> isFavorite(int productId);
  Future<List<PendingUpdateModel>> getPendingUpdates();
  Future<void> savePendingUpdate(PendingUpdateModel update);
  Future<void> removePendingUpdate(int productId);
  Future<void> updatePendingUpdate(PendingUpdateModel update);
  Future<void> clearSyncedUpdates();
}

class LocalDataSourceImpl implements LocalDataSource {
  final HiveService _hiveService;

  LocalDataSourceImpl(this._hiveService);

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final box = _hiveService.productsBox;
      return box.values.toList();
    } catch (e) {
      throw AppException.hiveFailure('Failed to read cached products', e);
    }
  }

  @override
  Future<void> saveProducts(List<ProductModel> products) async {
    try {
      final box = _hiveService.productsBox;
      final Map<int, ProductModel> productMap = {
        for (final p in products) p.id: p,
      };
      await box.putAll(productMap);
    } catch (e) {
      throw AppException.hiveFailure('Failed to save products', e);
    }
  }

  @override
  Future<void> saveProduct(ProductModel product) async {
    try {
      await _hiveService.productsBox.put(product.id, product);
    } catch (e) {
      throw AppException.hiveFailure('Failed to save product', e);
    }
  }

  @override
  Future<ProductModel?> getProductById(int id) async {
    try {
      return _hiveService.productsBox.get(id);
    } catch (e) {
      throw AppException.hiveFailure('Failed to read product', e);
    }
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    try {
      return _hiveService.favoritesBox.values.toList();
    } catch (e) {
      throw AppException.hiveFailure('Failed to read favorites', e);
    }
  }

  @override
  Future<void> addFavorite(int productId) async {
    try {
      await _hiveService.favoritesBox.put(productId, productId);
    } catch (e) {
      throw AppException.hiveFailure('Failed to add favorite', e);
    }
  }

  @override
  Future<void> removeFavorite(int productId) async {
    try {
      await _hiveService.favoritesBox.delete(productId);
    } catch (e) {
      throw AppException.hiveFailure('Failed to remove favorite', e);
    }
  }

  @override
  Future<bool> isFavorite(int productId) async {
    try {
      return _hiveService.favoritesBox.containsKey(productId);
    } catch (e) {
      throw AppException.hiveFailure('Failed to check favorite', e);
    }
  }

  @override
  Future<List<PendingUpdateModel>> getPendingUpdates() async {
    try {
      return _hiveService.pendingUpdatesBox.values
          .where((u) => !u.synced)
          .toList();
    } catch (e) {
      throw AppException.hiveFailure('Failed to read pending updates', e);
    }
  }

  @override
  Future<void> savePendingUpdate(PendingUpdateModel update) async {
    try {
      await _hiveService.pendingUpdatesBox.put(update.productId, update);
    } catch (e) {
      throw AppException.hiveFailure('Failed to save pending update', e);
    }
  }

  @override
  Future<void> removePendingUpdate(int productId) async {
    try {
      await _hiveService.pendingUpdatesBox.delete(productId);
    } catch (e) {
      throw AppException.hiveFailure('Failed to remove pending update', e);
    }
  }

  @override
  Future<void> updatePendingUpdate(PendingUpdateModel update) async {
    try {
      await _hiveService.pendingUpdatesBox.put(update.productId, update);
    } catch (e) {
      throw AppException.hiveFailure('Failed to update pending update', e);
    }
  }

  @override
  Future<void> clearSyncedUpdates() async {
    try {
      final box = _hiveService.pendingUpdatesBox;
      final keysToDelete = box.values
          .where((u) => u.synced)
          .map((u) => u.productId)
          .toList();
      for (final key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      throw AppException.hiveFailure('Failed to clear synced updates', e);
    }
  }
}
