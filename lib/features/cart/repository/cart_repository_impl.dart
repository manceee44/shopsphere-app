import '../../../core/services/hive_service.dart';
import '../../../core/utils/app_exception.dart';
import '../../products/model/product_model.dart';
import '../model/cart_item_model.dart';
import 'cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final HiveService _hiveService;

  CartRepositoryImpl(this._hiveService);

  @override
  Future<List<CartItemModel>> getCartItems() async {
    try {
      return _hiveService.cartBox.values.toList();
    } catch (e) {
      throw AppException.hiveFailure('Failed to read cart', e);
    }
  }

  @override
  Future<void> addToCart(ProductModel product) async {
    try {
      final box = _hiveService.cartBox;
      final existing = box.get(product.id);
      if (existing != null) {
        await box.put(
          product.id,
          existing.copyWith(quantity: existing.quantity + 1),
        );
      } else {
        await box.put(
          product.id,
          CartItemModel(
            productId: product.id,
            title: product.title,
            image: product.thumbnail,
            price: product.price,
            quantity: 1,
          ),
        );
      }
    } catch (e) {
      throw AppException.hiveFailure('Failed to add to cart', e);
    }
  }

  @override
  Future<void> removeFromCart(int productId) async {
    try {
      await _hiveService.cartBox.delete(productId);
    } catch (e) {
      throw AppException.hiveFailure('Failed to remove from cart', e);
    }
  }

  @override
  Future<void> increaseQuantity(int productId) async {
    try {
      final box = _hiveService.cartBox;
      final item = box.get(productId);
      if (item == null) return;
      await box.put(productId, item.copyWith(quantity: item.quantity + 1));
    } catch (e) {
      throw AppException.hiveFailure('Failed to update quantity', e);
    }
  }

  @override
  Future<void> decreaseQuantity(int productId) async {
    try {
      final box = _hiveService.cartBox;
      final item = box.get(productId);
      if (item == null) return;
      if (item.quantity <= 1) {
        await box.delete(productId);
      } else {
        await box.put(productId, item.copyWith(quantity: item.quantity - 1));
      }
    } catch (e) {
      throw AppException.hiveFailure('Failed to update quantity', e);
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await _hiveService.cartBox.clear();
    } catch (e) {
      throw AppException.hiveFailure('Failed to clear cart', e);
    }
  }

  @override
  double calculateTotal(List<CartItemModel> items) {
    return items.fold(0.0, (sum, item) => sum + item.lineTotal);
  }

  @override
  int cartItemCount(List<CartItemModel> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}
