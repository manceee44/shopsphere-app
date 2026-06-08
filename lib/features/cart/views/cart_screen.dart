import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../controller/cart_controller.dart';
import '../model/cart_item_model.dart';

class CartScreen extends GetView<CartController> {
  final bool embedded;
  final VoidCallback? onStartShopping;

  const CartScreen({
    super.key,
    this.embedded = false,
    this.onStartShopping,
  });

  @override
  Widget build(BuildContext context) {
    final content = Obx(() {
      if (controller.isLoading.value && controller.cartItems.isEmpty) {
        return const AppLoader();
      }

      if (controller.cartItems.isEmpty) {
        return EmptyStateWidget(
          icon: Icons.shopping_cart_outlined,
          title: AppStrings.cartEmpty,
          subtitle: AppStrings.startShopping,
          actionLabel: AppStrings.startShopping,
          onAction: onStartShopping,
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
              itemCount: controller.cartItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = controller.cartItems[index];
                return _CartItemCard(
                  item: item,
                  onIncrease: () => controller.increaseQuantity(item.productId),
                  onDecrease: () => controller.decreaseQuantity(item.productId),
                  onRemove: () => controller.removeFromCart(item.productId),
                );
              },
            ),
          ),
          _CartSummary(total: controller.calculateTotal()),
        ],
      );
    });

    if (embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              AppStrings.cart,
              style: AppTextStyles.headlineMedium,
            ),
          ),
          Expanded(child: content),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.cart)),
      body: content,
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: item.image,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  AppHelpers.formatPrice(item.price),
                  style: AppTextStyles.price.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _QtyButton(icon: Icons.remove, onTap: onDecrease),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.quantity}',
                        style: AppTextStyles.titleMedium,
                      ),
                    ),
                    _QtyButton(icon: Icons.add, onTap: onIncrease),
                    const Spacer(),
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final double total;

  const _CartSummary({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppStrings.subtotal, style: AppTextStyles.bodySmall),
                  Text(
                    AppHelpers.formatPrice(total),
                    style: AppTextStyles.priceLarge.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),
            CustomButton(
              label: AppStrings.checkout,
              width: 140,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
