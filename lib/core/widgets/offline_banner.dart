import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../dependency/injection.dart';
import '../network/network_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../../features/products/controller/product_controller.dart';
import '../../features/products/model/data_source_type.dart';

class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner>
    with SingleTickerProviderStateMixin {
  bool _isConnected = true;
  bool _showOnlineMessage = false;
  StreamSubscription<bool>? _subscription;
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _animController.forward();
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    final networkInfo = sl<NetworkInfo>();
    _isConnected = await networkInfo.isConnected;
    if (mounted) setState(() {});

    _subscription = networkInfo.onConnectivityChanged.listen((connected) {
      if (!mounted) return;
      if (connected && !_isConnected) {
        setState(() {
          _isConnected = true;
          _showOnlineMessage = true;
        });
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showOnlineMessage = false);
        });
      } else if (!connected) {
        setState(() {
          _isConnected = false;
          _showOnlineMessage = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showOffline = !_isConnected;
    final showOnline = _showOnlineMessage && _isConnected;

    if (!showOffline && !showOnline) {
      return Obx(() {
        if (!Get.isRegistered<ProductController>()) {
          return const SizedBox.shrink();
        }
        final source = Get.find<ProductController>().dataSource.value;
        if (source == DataSourceType.cache && _isConnected) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: _BannerContent(
              icon: Icons.cloud_off_outlined,
              iconColor: AppColors.warning,
              backgroundColor: AppColors.offlineBanner,
              title: 'Showing Cached Products',
              subtitle: 'Pull to refresh for latest data',
            ),
          );
        }
        return const SizedBox.shrink();
      });
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: showOffline
            ? _BannerContent(
                key: const ValueKey('offline'),
                icon: Icons.wifi_off_rounded,
                iconColor: AppColors.warning,
                backgroundColor: AppColors.offlineBanner,
                title: 'Offline Mode',
                subtitle: 'Showing cached products',
              )
            : _BannerContent(
                key: const ValueKey('online'),
                icon: Icons.check_circle_rounded,
                iconColor: AppColors.success,
                backgroundColor: AppColors.onlineBanner,
                title: 'Connected',
                subtitle: 'Data synced successfully',
              ),
      ),
    );
  }
}

class _BannerContent extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String title;
  final String subtitle;

  const _BannerContent({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge.copyWith(fontSize: 13)),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
