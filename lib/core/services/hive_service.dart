import 'package:hive_flutter/hive_flutter.dart';

import '../../features/cart/model/cart_item_model.dart';
import '../../features/products/model/pending_update_model.dart';
import '../../features/products/model/product_model.dart';
import '../constants/app_constants.dart';
import '../utils/app_exception.dart';
import '../utils/app_logger.dart';

class HiveService {
  Box<ProductModel>? _productsBox;
  Box<int>? _favoritesBox;
  Box<PendingUpdateModel>? _pendingUpdatesBox;
  Box<CartItemModel>? _cartBox;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PendingUpdateModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CartItemModelAdapter());
    }

    _productsBox = await Hive.openBox<ProductModel>(AppConstants.productsBox);
    _favoritesBox = await Hive.openBox<int>(AppConstants.favoritesBox);
    _pendingUpdatesBox =
        await Hive.openBox<PendingUpdateModel>(AppConstants.pendingUpdatesBox);
    _cartBox = await Hive.openBox<CartItemModel>(AppConstants.cartBox);

    AppLogger.info('Hive initialized successfully');
  }

  Box<ProductModel> get productsBox {
    if (_productsBox == null || !_productsBox!.isOpen) {
      throw AppException.hiveFailure('Products box is not initialized');
    }
    return _productsBox!;
  }

  Box<int> get favoritesBox {
    if (_favoritesBox == null || !_favoritesBox!.isOpen) {
      throw AppException.hiveFailure('Favorites box is not initialized');
    }
    return _favoritesBox!;
  }

  Box<PendingUpdateModel> get pendingUpdatesBox {
    if (_pendingUpdatesBox == null || !_pendingUpdatesBox!.isOpen) {
      throw AppException.hiveFailure('Pending updates box is not initialized');
    }
    return _pendingUpdatesBox!;
  }

  Box<CartItemModel> get cartBox {
    if (_cartBox == null || !_cartBox!.isOpen) {
      throw AppException.hiveFailure('Cart box is not initialized');
    }
    return _cartBox!;
  }

  Future<void> clearAll() async {
    await productsBox.clear();
    await favoritesBox.clear();
    await pendingUpdatesBox.clear();
    await cartBox.clear();
  }
}
