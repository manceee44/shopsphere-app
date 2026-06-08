import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/app_logger.dart';
import '../model/data_source_type.dart';
import '../model/product_model.dart';
import '../repository/product_repository.dart';

enum ProductListState { initial, loading, loaded, error, empty }

class ProductController extends GetxController {
  final ProductRepository _repository;

  ProductController(this._repository);

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<ProductModel> allCachedProducts = <ProductModel>[].obs;
  final RxList<ProductModel> displayedProducts = <ProductModel>[].obs;

  final Rx<ProductListState> listState = ProductListState.initial.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final Rx<DataSourceType> dataSource = DataSourceType.cache.obs;

  int _currentPage = 0;
  int _totalProducts = 0;
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  void onInit() {
    super.onInit();
    _initializeProducts();
  }

  Future<void> _initializeProducts() async {
    await _loadCachedDataImmediately();
    _fetchFreshDataInBackground();
  }

  Future<void> _loadCachedDataImmediately() async {
    try {
      listState.value = ProductListState.loading;
      final cached = await _repository.getCachedProducts();

      if (cached.isNotEmpty) {
        allCachedProducts.assignAll(cached);
        products.assignAll(cached.take(AppConstants.pageSize).toList());
        displayedProducts.assignAll(products);
        _totalProducts = cached.length;
        _currentPage = 0;
        _hasMore = cached.length > AppConstants.pageSize;
        dataSource.value = DataSourceType.cache;
        listState.value = ProductListState.loaded;
        AppLogger.info('Loaded ${cached.length} products from cache');
      } else {
        await loadProducts(refresh: true);
      }
    } catch (e) {
      AppLogger.error('Failed to load cache', e);
      await loadProducts(refresh: true);
    }
  }

  Future<void> _fetchFreshDataInBackground() async {
    try {
      final hasChanged = await _repository.refreshProductsInBackground();
      if (hasChanged) {
        final cached = await _repository.getCachedProducts();
        allCachedProducts.assignAll(cached);
        _applySearch();
        dataSource.value = DataSourceType.server;
        listState.value =
            displayedProducts.isEmpty ? ProductListState.empty : ProductListState.loaded;
      }
    } catch (e) {
      AppLogger.error('Background refresh error', e);
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
      isRefreshing.value = true;
      if (products.isEmpty) {
        listState.value = ProductListState.loading;
      }
    } else {
      if (!_hasMore || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    errorMessage.value = '';

    try {
      final result = await _repository.getProducts(
        page: _currentPage,
        limit: AppConstants.pageSize,
      );

      dataSource.value = result.source;
      _totalProducts = result.total;

      if (refresh) {
        products.assignAll(result.products);
        if (_currentPage == 0) {
          allCachedProducts.assignAll(
            await _repository.getCachedProducts(),
          );
        }
      } else {
        products.addAll(result.products);
      }

      _hasMore = products.length < _totalProducts;
      _currentPage++;

      _applySearch();

      listState.value = displayedProducts.isEmpty
          ? ProductListState.empty
          : ProductListState.loaded;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      if (products.isEmpty) {
        listState.value = ProductListState.error;
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      if (products.isEmpty) {
        listState.value = ProductListState.error;
      }
    } finally {
      isLoadingMore.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refreshProducts() => loadProducts(refresh: true);

  Future<void> loadMoreProducts() {
    if (searchQuery.value.isNotEmpty) return Future.value();
    return loadProducts();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _applySearch();
  }

  void _applySearch() {
    if (searchQuery.value.trim().isEmpty) {
      displayedProducts.assignAll(products);
    } else {
      final source = allCachedProducts.isNotEmpty
          ? allCachedProducts
          : products;
      displayedProducts.assignAll(
        _repository.searchProducts(source, searchQuery.value),
      );
    }

    listState.value = displayedProducts.isEmpty
        ? ProductListState.empty
        : ProductListState.loaded;
  }

  void updateProductInList(ProductModel updated) {
    final productIndex = products.indexWhere((p) => p.id == updated.id);
    if (productIndex != -1) {
      products[productIndex] = updated;
    }

    final cacheIndex =
        allCachedProducts.indexWhere((p) => p.id == updated.id);
    if (cacheIndex != -1) {
      allCachedProducts[cacheIndex] = updated;
    }

    _applySearch();
  }
}
