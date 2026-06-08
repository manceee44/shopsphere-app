import '../model/data_source_type.dart';
import '../model/pending_update_model.dart';
import '../model/product_model.dart';

class ProductsResult {
  final List<ProductModel> products;
  final int total;
  final DataSourceType source;

  ProductsResult({
    required this.products,
    required this.total,
    required this.source,
  });
}

abstract class ProductRepository {
  Future<ProductsResult> getProducts({required int page, required int limit});
  Future<List<ProductModel>> getCachedProducts();
  Future<void> saveProducts(List<ProductModel> products);
  List<ProductModel> searchProducts(List<ProductModel> products, String query);
  Future<ProductModel?> getProductById(int id);
  Future<ProductModel> updateProductOffline({
    required int productId,
    required String title,
    required double price,
  });
  Future<List<PendingUpdateModel>> getPendingUpdates();
  Future<List<PendingUpdateModel>> syncPendingUpdates();
  Future<bool> refreshProductsInBackground();
}
