import 'package:flutter/material.dart';

import 'shimmer_card.dart';

export 'shimmer_card.dart'
    show DetailShimmerLoader, ProductGridShimmer, ListShimmerLoader;

class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: ProductGridShimmer());
  }
}

class ProductShimmerLoader extends StatelessWidget {
  final int crossAxisCount;

  const ProductShimmerLoader({super.key, this.crossAxisCount = 2});

  @override
  Widget build(BuildContext context) {
    return ProductGridShimmer(crossAxisCount: crossAxisCount);
  }
}
