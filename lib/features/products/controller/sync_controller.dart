import 'package:get/get.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/utils/app_logger.dart';
import '../repository/product_repository.dart';
import 'favorite_controller.dart';
import 'product_controller.dart';

class SyncController extends GetxController {
  final SyncService _syncService;
  final ProductRepository _repository;

  SyncController(this._syncService, this._repository);

  final RxBool isSyncing = false.obs;
  final RxString syncMessage = ''.obs;
  final RxInt pendingCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _syncService.startListening();
    _initPendingSync();
  }

  Future<void> _initPendingSync() async {
    await _updatePendingCount();
    if (pendingCount.value > 0) {
      await syncNow();
    }
  }

  @override
  void onClose() {
    _syncService.stopListening();
    super.onClose();
  }

  Future<void> _updatePendingCount() async {
    try {
      final pending = await _repository.getPendingUpdates();
      pendingCount.value = pending.length;
    } catch (_) {
      // Ignore on init if offline
    }
  }

  Future<void> syncNow() async {
    if (isSyncing.value) return;

    isSyncing.value = true;
    syncMessage.value = '';

    await _syncService.syncPendingUpdates(
      onComplete: (success, message) {
        syncMessage.value = message ?? '';
        if (success) {
          _refreshProductLists();
        }
      },
    );

    isSyncing.value = false;
  }

  void _refreshProductLists() {
    if (Get.isRegistered<ProductController>()) {
      Get.find<ProductController>().refreshProducts();
    }
    if (Get.isRegistered<FavoriteController>()) {
      Get.find<FavoriteController>().loadFavorites();
    }
  }

  Future<void> onConnectivityRestored() async {
    AppLogger.info('Connectivity restored - triggering sync');
    await syncNow();
  }
}
