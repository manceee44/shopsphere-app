import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/favorite_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/favorite_controller.dart';

class FavoritesScreen extends GetView<FavoriteController> {
  final bool embedded;

  const FavoritesScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final content = Obx(() {
      if (controller.isLoading.value) {
        return ProductShimmerLoader(
          crossAxisCount: Responsive.gridCrossAxisCount(context),
        );
      }

      if (controller.favoriteProducts.isEmpty) {
        return AppEmpty(
          message: AppStrings.noFavorites,
          icon: Icons.favorite_border_rounded,
          subtitle: 'Start adding products you love',
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadFavorites,
        color: AppColors.primary,
        child: GridView.builder(
          padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.gridCrossAxisCount(context),
            childAspectRatio: Responsive.cardAspectRatio(context),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: controller.favoriteProducts.length,
          itemBuilder: (context, index) {
            final product = controller.favoriteProducts[index];
            return ProductCard(
              product: product,
              onTap: () => Get.toNamed(
                AppRoutes.productDetail,
                arguments: product.id,
              ),
              favoriteButton: FavoriteButton(productId: product.id),
            );
          },
        ),
      );
    });

    if (embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              AppStrings.favorites,
              style: AppTextStyles.headlineMedium,
            ),
          ),
          Expanded(child: content),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favorites)),
      body: content,
    );
  }
}
