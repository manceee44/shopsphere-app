import 'package:get/get.dart';

import '../../../core/utils/app_exception.dart';
import '../model/product_model.dart';
import '../repository/product_repository.dart';
import 'favorite_controller.dart';
import 'product_controller.dart';
import 'sync_controller.dart';

enum DetailState { loading, loaded, error }

class ProductDetailController extends GetxController {
  final ProductRepository _repository;

  ProductDetailController(this._repository);

  final Rx<ProductModel?> product = Rx<ProductModel?>(null);
  final Rx<DetailState> detailState = DetailState.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isSaving = false.obs;

  late int productId;

  @override
  void onInit() {
    super.onInit();
    productId = Get.arguments as int;
    loadProduct();
  }

  Future<void> loadProduct() async {
    detailState.value = DetailState.loading;
    errorMessage.value = '';

    try {
      final result = await _repository.getProductById(productId);
      if (result == null) {
        throw AppException.emptyResponse();
      }
      product.value = result;
      detailState.value = DetailState.loaded;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      detailState.value = DetailState.error;
    } catch (e) {
      errorMessage.value = 'Failed to load product';
      detailState.value = DetailState.error;
    }
  }

  Future<bool> updateProduct({
    required String title,
    required double price,
  }) async {
    isSaving.value = true;
    try {
      final updated = await _repository.updateProductOffline(
        productId: productId,
        title: title,
        price: price,
      );

      product.value = updated;

      if (Get.isRegistered<ProductController>()) {
        Get.find<ProductController>().updateProductInList(updated);
      }
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().refreshFavoriteProduct(updated);
      }
      if (Get.isRegistered<SyncController>()) {
        Get.find<SyncController>().syncNow();
      }

      return true;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'Failed to save changes';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
