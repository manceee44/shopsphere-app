import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_exception.dart';
import '../model/product_model.dart';

abstract class RemoteDataSource {
  Future<ProductsResponse> getProducts({required int skip, required int limit});
  Future<ProductModel> getProductById(int id);
  Future<ProductModel> updateProduct({
    required int id,
    required String title,
    required double price,
  });
}

class ProductsResponse {
  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  ProductsResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final ApiClient _apiClient;

  RemoteDataSourceImpl(this._apiClient);

  @override
  Future<ProductsResponse> getProducts({
    required int skip,
    required int limit,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      AppConstants.productsEndpoint,
      queryParameters: {'skip': skip, 'limit': limit},
    );

    final data = response.data;
    if (data == null || data['products'] == null) {
      throw AppException.emptyResponse();
    }

    final products = (data['products'] as List<dynamic>)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return ProductsResponse(
      products: products,
      total: (data['total'] as num?)?.toInt() ?? products.length,
      skip: (data['skip'] as num?)?.toInt() ?? skip,
      limit: (data['limit'] as num?)?.toInt() ?? limit,
    );
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${AppConstants.productsEndpoint}/$id',
    );

    final data = response.data;
    if (data == null) {
      throw AppException.emptyResponse();
    }

    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> updateProduct({
    required int id,
    required String title,
    required double price,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '${AppConstants.productsEndpoint}/$id',
        data: {'title': title, 'price': price},
      );

      final data = response.data;
      if (data == null) {
        throw AppException.emptyResponse();
      }

      return ProductModel.fromJson(data);
    } on AppException {
      rethrow;
    }
  }
}
