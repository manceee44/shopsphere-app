import '../model/cart_item_model.dart';
import '../../products/model/product_model.dart';

abstract class CartRepository {
  Future<List<CartItemModel>> getCartItems();
  Future<void> addToCart(ProductModel product);
  Future<void> removeFromCart(int productId);
  Future<void> increaseQuantity(int productId);
  Future<void> decreaseQuantity(int productId);
  Future<void> clearCart();
  double calculateTotal(List<CartItemModel> items);
  int cartItemCount(List<CartItemModel> items);
}
