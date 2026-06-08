import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';

class ShimmerCard extends StatelessWidget {
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const ShimmerCard({
    super.key,
    this.height = 100,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}

class ProductGridShimmer extends StatelessWidget {
  final int crossAxisCount;

  const ProductGridShimmer({super.key, this.crossAxisCount = 2});

  @override
  Widget build(BuildContext context) {
    final aspectRatio = Responsive.cardAspectRatio(context);
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspectRatio,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const ShimmerCard(),
    );
  }
}

class DetailShimmerLoader extends StatelessWidget {
  const DetailShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerCard(height: 320, borderRadius: BorderRadius.all(Radius.circular(24))),
            const SizedBox(height: 24),
            const ShimmerCard(height: 28, width: 220),
            const SizedBox(height: 12),
            const ShimmerCard(height: 36, width: 120),
            const SizedBox(height: 20),
            Row(
              children: [
                const ShimmerCard(height: 32, width: 80, borderRadius: BorderRadius.all(Radius.circular(8))),
                const SizedBox(width: 8),
                const ShimmerCard(height: 32, width: 100, borderRadius: BorderRadius.all(Radius.circular(8))),
              ],
            ),
            const SizedBox(height: 24),
            const ShimmerCard(height: 16),
            const SizedBox(height: 8),
            const ShimmerCard(height: 16),
            const SizedBox(height: 8),
            const ShimmerCard(height: 16, width: 200),
          ],
        ),
      ),
    );
  }
}

class ListShimmerLoader extends StatelessWidget {
  const ListShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: ShimmerCard(height: 80),
      ),
    );
  }
}
