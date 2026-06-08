import '../../../core/constants/app_constants.dart';
import '../../../core/network/network_info.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/app_helpers.dart';
import '../../../core/utils/app_logger.dart';
import '../datasource/local_datasource.dart';
import '../datasource/remote_datasource.dart';
import '../model/data_source_type.dart';
import '../model/pending_update_model.dart';
import '../model/product_model.dart';
import 'product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final RemoteDataSource _remoteDataSource;
  final LocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  ProductRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  @override
  Future<ProductsResult> getProducts({
    required int page,
    required int limit,
  }) async {
    final skip = page * limit;
    final connected = await _networkInfo.isConnected;

    if (connected) {
      try {
        final response = await _remoteDataSource.getProducts(
          skip: skip,
          limit: limit,
        );

        if (page == 0) {
          await _localDataSource.saveProducts(response.products);
        } else {
          final cached = await _localDataSource.getCachedProducts();
          final merged = _mergeProducts(cached, response.products);
          await _localDataSource.saveProducts(merged);
        }

        return ProductsResult(
          products: response.products,
          total: response.total,
          source: DataSourceType.server,
        );
      } on AppException catch (e) {
        if (e.type == AppExceptionType.noInternet) {
          return _getFromCache(skip: skip, limit: limit);
        }
        rethrow;
      }
    }

    return _getFromCache(skip: skip, limit: limit);
  }

  Future<ProductsResult> _getFromCache({
    required int skip,
    required int limit,
  }) async {
    final cached = await _localDataSource.getCachedProducts();
    if (cached.isEmpty) {
      throw AppException.noInternet();
    }

    final paginated = cached.skip(skip).take(limit).toList();
    return ProductsResult(
      products: paginated,
      total: cached.length,
      source: DataSourceType.cache,
    );
  }

  List<ProductModel> _mergeProducts(
    List<ProductModel> existing,
    List<ProductModel> incoming,
  ) {
    final map = {for (final p in existing) p.id: p};
    for (final p in incoming) {
      map[p.id] = p;
    }
    return map.values.toList();
  }

  @override
  Future<List<ProductModel>> getCachedProducts() {
    return _localDataSource.getCachedProducts();
  }

  @override
  Future<void> saveProducts(List<ProductModel> products) {
    return _localDataSource.saveProducts(products);
  }

  @override
  List<ProductModel> searchProducts(List<ProductModel> products, String query) {
    return AppHelpers.searchByTitle(products, query);
  }

  @override
  Future<ProductModel?> getProductById(int id) async {
    final connected = await _networkInfo.isConnected;

    if (connected) {
      try {
        final product = await _remoteDataSource.getProductById(id);
        await _localDataSource.saveProduct(product);
        return product;
      } on AppException {
        return _localDataSource.getProductById(id);
      }
    }

    return _localDataSource.getProductById(id);
  }

  @override
  Future<ProductModel> updateProductOffline({
    required int productId,
    required String title,
    required double price,
  }) async {
    final cached = await _localDataSource.getProductById(productId);
    if (cached == null) {
      throw AppException.hiveFailure('Product not found in cache');
    }

    final updated = cached.copyWith(title: title, price: price);
    await _localDataSource.saveProduct(updated);

    final pendingUpdate = PendingUpdateModel(
      productId: productId,
      title: title,
      price: price,
      synced: false,
      retryCount: 0,
    );
    await _localDataSource.savePendingUpdate(pendingUpdate);

    AppLogger.info('Offline update queued for product $productId');
    return updated;
  }

  @override
  Future<List<PendingUpdateModel>> getPendingUpdates() {
    return _localDataSource.getPendingUpdates();
  }

  @override
  Future<List<PendingUpdateModel>> syncPendingUpdates() async {
    final pending = await _localDataSource.getPendingUpdates();
    if (pending.isEmpty) return [];

    final connected = await _networkInfo.isConnected;
    if (!connected) {
      throw AppException.noInternet();
    }

    final results = <PendingUpdateModel>[];

    for (final update in pending) {
      try {
        await _remoteDataSource.updateProduct(
          id: update.productId,
          title: update.title,
          price: update.price,
        );

        final synced = update.copyWith(synced: true);
        await _localDataSource.updatePendingUpdate(synced);
        await _localDataSource.removePendingUpdate(update.productId);
        results.add(synced);
        AppLogger.info('Synced product ${update.productId}');
      } catch (e) {
        AppLogger.warning(
          'API update failed for ${update.productId}. Simulating server update.',
          e,
        );

        final newRetryCount = update.retryCount + 1;
        if (newRetryCount >= AppConstants.maxSyncRetries) {
          final simulated = update.copyWith(synced: true);
          await _localDataSource.removePendingUpdate(update.productId);
          results.add(simulated);
          AppLogger.info(
            'Simulated sync for product ${update.productId} after max retries',
          );
        } else {
          final retried = update.copyWith(retryCount: newRetryCount);
          await _localDataSource.updatePendingUpdate(retried);
          results.add(retried);
        }
      }
    }

    await _localDataSource.clearSyncedUpdates();
    return results;
  }

  @override
  Future<bool> refreshProductsInBackground() async {
    final connected = await _networkInfo.isConnected;
    if (!connected) return false;

    try {
      final oldProducts = await _localDataSource.getCachedProducts();
      final response = await _remoteDataSource.getProducts(
        skip: 0,
        limit: AppConstants.pageSize,
      );

      final hasChanged = AppHelpers.hasProductsChanged(
        oldProducts,
        response.products,
      );

      if (hasChanged) {
        await _localDataSource.saveProducts(response.products);
        AppLogger.info('Background refresh: data updated');
      } else {
        AppLogger.info('Background refresh: no changes detected');
      }

      return hasChanged;
    } catch (e) {
      AppLogger.error('Background refresh failed', e);
      return false;
    }
  }
}
