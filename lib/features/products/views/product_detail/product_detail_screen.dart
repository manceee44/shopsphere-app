import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_helpers.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/favorite_button.dart';
import '../../../../core/widgets/rating_badge.dart';
import '../../../../core/widgets/shimmer_card.dart';
import '../../../cart/controller/cart_controller.dart';
import '../../controller/product_detail_controller.dart';
import '../../model/product_model.dart';

class ProductDetailScreen extends GetView<ProductDetailController> {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        title: 'Product Details',
        showBackButton: true,
        actions: [
          Obx(() {
            final product = controller.product.value;
            if (product == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FavoriteButton(
                productId: product.id,
                filledBackground: false,
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        switch (controller.detailState.value) {
          case DetailState.loading:
            return const DetailShimmerLoader();
          case DetailState.error:
            return AppError(
              message: controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : AppStrings.somethingWentWrong,
              onRetry: controller.loadProduct,
            );
          case DetailState.loaded:
            return _ProductDetailContent(product: controller.product.value!);
        }
      }),
      bottomNavigationBar: Obx(() {
        if (controller.detailState.value != DetailState.loaded) {
          return const SizedBox.shrink();
        }
        final product = controller.product.value!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              label: AppStrings.addToCart,
              icon: Icons.shopping_cart_outlined,
              onPressed: () async {
                await Get.find<CartController>().addToCart(product);
                Get.snackbar(
                  AppStrings.cart,
                  AppStrings.addedToCart,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                  duration: const Duration(seconds: 2),
                );
              },
            ),
          ),
        );
      }),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  final ProductModel product;

  const _ProductDetailContent({required this.product});

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    final imageHeight = (Responsive.width(context) * 0.75).clamp(220.0, 360.0);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'product_${product.id}',
            child: Container(
              margin: EdgeInsets.all(horizontalPadding),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: product.thumbnail,
                  width: double.infinity,
                  height: imageHeight,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => ShimmerCard(height: imageHeight),
                  errorWidget: (_, __, ___) => Container(
                    height: imageHeight,
                    color: AppColors.border,
                    child: const Icon(Icons.broken_image, size: 48),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Badge(
                      label: product.category,
                      color: AppColors.primary,
                    ),
                    if (product.brand.isNotEmpty)
                      _Badge(
                        label: product.brand,
                        color: AppColors.secondary,
                      ),
                    RatingBadge(rating: product.rating),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  product.title,
                  style: AppTextStyles.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  AppHelpers.formatPrice(product.price),
                  style: AppTextStyles.priceLarge,
                ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.description,
                  style: AppTextStyles.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelLarge.copyWith(
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }
}
