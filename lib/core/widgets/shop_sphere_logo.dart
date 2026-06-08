import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ShopSphereLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const ShopSphereLogo({
    super.key,
    this.size = 100,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Icon(
        Icons.shopping_bag_rounded,
        size: size * 0.48,
        color: Colors.white,
      ),
    );
  }
}
