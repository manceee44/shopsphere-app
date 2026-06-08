import 'package:get/get.dart';

import '../../products/model/product_model.dart';
import '../model/cart_item_model.dart';
import '../repository/cart_repository.dart';

class CartController extends GetxController {
  final CartRepository _repository;

  CartController(this._repository);

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    isLoading.value = true;
    try {
      final items = await _repository.getCartItems();
      cartItems.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addToCart(ProductModel product) async {
    await _repository.addToCart(product);
    await loadCart();
  }

  Future<void> removeFromCart(int productId) async {
    await _repository.removeFromCart(productId);
    cartItems.removeWhere((item) => item.productId == productId);
  }

  Future<void> increaseQuantity(int productId) async {
    await _repository.increaseQuantity(productId);
    await loadCart();
  }

  Future<void> decreaseQuantity(int productId) async {
    await _repository.decreaseQuantity(productId);
    await loadCart();
  }

  Future<void> clearCart() async {
    await _repository.clearCart();
    cartItems.clear();
  }

  double calculateTotal() => _repository.calculateTotal(cartItems);

  int cartItemCount() => _repository.cartItemCount(cartItems);
}
