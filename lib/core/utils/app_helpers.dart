import 'package:intl/intl.dart';

import '../../features/products/model/product_model.dart';

class AppHelpers {
  AppHelpers._();

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static String formatPrice(double price) => _currencyFormat.format(price);

  static String formatRating(double rating) => rating.toStringAsFixed(1);

  /// Efficiently compares two product lists and returns true if data changed.
  static bool hasProductsChanged(
    List<ProductModel> oldList,
    List<ProductModel> newList,
  ) {
    if (oldList.length != newList.length) return true;

    final oldMap = {for (final p in oldList) p.id: p};
    for (final product in newList) {
      final old = oldMap[product.id];
      if (old == null) return true;
      if (old.title != product.title ||
          old.price != product.price ||
          old.thumbnail != product.thumbnail ||
          old.category != product.category ||
          old.rating != product.rating) {
        return true;
      }
    }
    return false;
  }

  static List<ProductModel> searchByTitle(
    List<ProductModel> products,
    String query,
  ) {
    if (query.trim().isEmpty) return products;
    final lowerQuery = query.toLowerCase().trim();
    return products
        .where((p) => p.title.toLowerCase().contains(lowerQuery))
        .toList();
  }
}
