import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../cart/controller/cart_controller.dart';
import '../../../cart/views/cart_screen.dart';
import '../../../profile/views/profile_screen.dart';
import '../../controller/product_controller.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_tab.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  int _currentIndex = 0;

  void _goToHome() => setState(() => _currentIndex = 0);

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeWrapper(),
      const FavoritesScreen(embedded: true),
      CartScreen(embedded: true, onStartShopping: _goToHome),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: OfflineBanner(),
          ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final cartCount = Get.find<CartController>().cartItemCount();
        return NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() => _currentIndex = index);
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.favorite_outline),
              selectedIcon: Icon(Icons.favorite_rounded),
              label: 'Like',
            ),
            NavigationDestination(
              icon: _CartNavIcon(count: cartCount, selected: false),
              selectedIcon: _CartNavIcon(count: cartCount, selected: true),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        );
      }),
    );
  }
}

class _CartNavIcon extends StatelessWidget {
  final int count;
  final bool selected;

  const _CartNavIcon({required this.count, required this.selected});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      selected ? Icons.shopping_cart_rounded : Icons.shopping_cart_outlined,
    );
    if (count <= 0) return icon;
    return Badge(
      isLabelVisible: true,
      label: Text('$count'),
      backgroundColor: AppColors.primary,
      child: icon,
    );
  }
}

class _HomeWrapper extends StatelessWidget {
  const _HomeWrapper();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    return RefreshIndicator(
      onRefresh: controller.refreshProducts,
      color: AppColors.primary,
      child: const HomeTab(),
    );
  }
}
