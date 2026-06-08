import 'dart:async';

import '../../features/products/model/pending_update_model.dart';
import '../../features/products/repository/product_repository.dart';
import '../network/network_info.dart';
import '../utils/app_logger.dart';

typedef SyncCallback = void Function(bool success, String? message);

class SyncService {
  final ProductRepository _repository;
  final NetworkInfo _networkInfo;

  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;

  SyncService(this._repository, this._networkInfo);

  bool get isSyncing => _isSyncing;

  void startListening() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription =
        _networkInfo.onConnectivityChanged.listen((connected) {
      if (connected) {
        AppLogger.info('Internet restored. Starting auto sync...');
        syncPendingUpdates();
      }
    });
  }

  void stopListening() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  Future<List<PendingUpdateModel>> syncPendingUpdates({
    SyncCallback? onComplete,
  }) async {
    if (_isSyncing) {
      AppLogger.warning('Sync already in progress. Skipping duplicate sync.');
      return [];
    }

    final connected = await _networkInfo.isConnected;
    if (!connected) {
      AppLogger.warning('No internet. Sync postponed.');
      onComplete?.call(false, 'No internet connection');
      return [];
    }

    _isSyncing = true;
    try {
      final results = await _repository.syncPendingUpdates();
      final failed = results.where((r) => !r.synced).length;
      if (failed == 0 && results.isNotEmpty) {
        onComplete?.call(true, 'All changes synced successfully');
      } else if (results.isEmpty) {
        onComplete?.call(true, null);
      } else {
        onComplete?.call(false, '$failed update(s) failed to sync');
      }
      return results;
    } catch (e) {
      AppLogger.error('Sync failed', e);
      onComplete?.call(false, 'Sync failed');
      return [];
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() {
    stopListening();
  }
}
