import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/auth_storage_service.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/favorite_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/shimmer_card.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/product_controller.dart';
import '../../model/product_model.dart';
import '../widgets/search_bar_widget.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ProductController _controller = Get.find<ProductController>();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadMoreProducts();
    }
  }

  List<String> _getCategories() {
    final products = _controller.allCachedProducts.isNotEmpty
        ? _controller.allCachedProducts
        : _controller.products;
    final categories = products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...categories];
  }

  List<ProductModel> _getFilteredProducts() {
    var items = _controller.displayedProducts.toList();
    if (_selectedCategory != 'All') {
      items = items.where((p) => p.category == _selectedCategory).toList();
    }
    return items;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthStorageService>();
    final crossAxisCount = Responsive.gridCrossAxisCount(context);
    final padding = Responsive.horizontalPadding(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: CustomScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(padding, 8, padding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.helloUser} ${auth.userName} 👋',
                  style: AppTextStyles.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.findFavoriteProduct,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 20),
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: (query) {
                    setState(() => _selectedCategory = 'All');
                    _controller.onSearchChanged(query);
                  },
                ),
                const SizedBox(height: 16),
                Obx(() {
                  final categories = _getCategories();
                  return SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return CategoryChip(
                          label: _capitalize(category),
                          isSelected: _selectedCategory == category,
                          onTap: () =>
                              setState(() => _selectedCategory = category),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        Obx(() => _buildProductSlivers(context, crossAxisCount, padding)),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
        ),
      ],
      ),
    );
  }

  Widget _scrollableState(Widget child) {
    return SliverFillRemaining(
      hasScrollBody: true,
      child: child,
    );
  }

  Widget _buildProductSlivers(
    BuildContext context,
    int crossAxisCount,
    double padding,
  ) {
    switch (_controller.listState.value) {
      case ProductListState.initial:
      case ProductListState.loading:
        return SliverFillRemaining(
          child: ProductShimmerLoader(crossAxisCount: crossAxisCount),
        );
      case ProductListState.error:
        return _scrollableState(
          AppError(
            message: _controller.errorMessage.value.isNotEmpty
                ? _controller.errorMessage.value
                : AppStrings.somethingWentWrong,
            onRetry: _controller.refreshProducts,
          ),
        );
      case ProductListState.empty:
        return _scrollableState(
          AppEmpty(
            message: _controller.searchQuery.value.isNotEmpty
                ? AppStrings.noSearchResults
                : AppStrings.noProducts,
            icon: Icons.search_off_rounded,
            actionLabel: AppStrings.retry,
            onAction: _controller.refreshProducts,
            compact: MediaQuery.viewInsetsOf(context).bottom > 0,
          ),
        );
      case ProductListState.loaded:
        final filtered = _getFilteredProducts();
        if (filtered.isEmpty) {
          return _scrollableState(
            AppEmpty(
              message: AppStrings.noSearchResults,
              icon: Icons.filter_alt_off_outlined,
              compact: MediaQuery.viewInsetsOf(context).bottom > 0,
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: Responsive.cardAspectRatio(context),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= filtered.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: ShimmerCard(height: 40, borderRadius: BorderRadius.all(Radius.circular(12))),
                  );
                }

                final product = filtered[index];
                return ProductCard(
                  product: product,
                  onTap: () => Get.toNamed(
                    AppRoutes.productDetail,
                    arguments: product.id,
                  ),
                  favoriteButton: FavoriteButton(productId: product.id),
                );
              },
              childCount: filtered.length +
                  (_controller.isLoadingMore.value &&
                          _controller.searchQuery.value.isEmpty
                      ? 1
                      : 0),
            ),
          ),
        );
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
