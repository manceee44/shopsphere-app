class AppConstants {
  AppConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '/products';

  static const int pageSize = 20;
  static const int connectTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  static const String productsBox = 'products_box';
  static const String favoritesBox = 'favorites_box';
  static const String pendingUpdatesBox = 'pending_updates_box';
  static const String cartBox = 'cart_box';

  static const String productsCacheKey = 'products_cache';
  static const String favoritesKey = 'favorite_ids';

  static const int maxSyncRetries = 3;
}
