import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/products/controller/favorite_controller.dart';
import '../theme/app_colors.dart';

class FavoriteButton extends StatelessWidget {
  final int productId;
  final double size;
  final bool filledBackground;

  const FavoriteButton({
    super.key,
    required this.productId,
    this.size = 20,
    this.filledBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FavoriteController>();

    return Obx(() {
      final isFavorite = controller.isFavorite(productId);
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.toggleFavorite(productId),
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            padding: const EdgeInsets.all(8),
            decoration: filledBackground
                ? BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                      ),
                    ],
                  )
                : null,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: child,
              ),
              child: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite ? AppColors.favorite : AppColors.textHint,
                size: size,
              ),
            ),
          ),
        ),
      );
    });
  }
}
