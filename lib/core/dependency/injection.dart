import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';

import '../../features/cart/controller/cart_controller.dart';
import '../../features/cart/repository/cart_repository.dart';
import '../../features/cart/repository/cart_repository_impl.dart';
import '../../features/products/controller/favorite_controller.dart';
import '../../features/products/controller/product_controller.dart';
import '../../features/products/controller/product_detail_controller.dart';
import '../../features/products/controller/sync_controller.dart';
import '../../features/products/datasource/local_datasource.dart';
import '../../features/products/datasource/remote_datasource.dart';
import '../../features/products/repository/product_repository.dart';
import '../../features/products/repository/product_repository_impl.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../services/hive_service.dart';
import '../services/sync_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );
  sl.registerLazySingleton<HiveService>(() => HiveService());
  await sl<HiveService>().init();

  // Data sources
  sl.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<LocalDataSource>(
    () => LocalDataSourceImpl(sl<HiveService>()),
  );

  // Cart
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(sl<HiveService>()),
  );

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      sl<RemoteDataSource>(),
      sl<LocalDataSource>(),
      sl<NetworkInfo>(),
    ),
  );

  // Services
  sl.registerLazySingleton<SyncService>(
    () => SyncService(sl<ProductRepository>(), sl<NetworkInfo>()),
  );

  // Controllers
  sl.registerFactory<ProductController>(
    () => ProductController(sl<ProductRepository>()),
  );
  sl.registerFactory<FavoriteController>(
    () => FavoriteController(sl<LocalDataSource>()),
  );
  sl.registerFactory<SyncController>(
    () => SyncController(sl<SyncService>(), sl<ProductRepository>()),
  );
  sl.registerFactory<ProductDetailController>(
    () => ProductDetailController(sl<ProductRepository>()),
  );
  sl.registerFactory<CartController>(
    () => CartController(sl<CartRepository>()),
  );
}
