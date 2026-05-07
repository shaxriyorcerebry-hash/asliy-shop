import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/mock/products_data.dart';

import '../../../shared/widgets/product_card.dart';
import '../../../shared/providers/favorites_provider.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedColor = 0;
  int _selectedSize = 0;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final product = getProductById(widget.productId);

    if (product == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Mahsulot topilmadi', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('Orqaga'),
              ),
            ],
          ),
        ),
      );
    }

    final isFav = ref.watch(favoritesProvider).contains(product.id);
    final related = getRelatedProducts(product.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 360,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _CircleButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: _CircleButton(
                      icon: isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFav ? AppColors.favorite : null,
                      onTap: () =>
                          ref.read(favoritesProvider.notifier).toggle(product.id),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 8,
                      bottom: 8,
                      right: 8,
                    ),
                    child: _CircleButton(
                      icon: Icons.share_rounded,
                      onTap: () {},
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                      ),
                      if (product.oldPrice != null)
                        Positioned(
                          top: 100,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.favorite,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusXXL,
                              ),
                            ),
                            child: Text(
                              'Sale',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppConstants.radiusXXL),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.paddingXL,
                    AppConstants.paddingXL,
                    AppConstants.paddingXL,
                    AppConstants.paddingXL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & Store
                      Text(
                        '${product.category} · ${product.store}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Title
                      Text(product.title, style: AppTextStyles.displayMedium),
                      const SizedBox(height: 6),

                      // Rating
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFFACC15),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${product.rating}',
                            style: AppTextStyles.labelLarge,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '· ${product.reviews} ta sharh',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Price
                      Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                              colors: [
                                AppColors.gradientStart,
                                AppColors.gradientEnd,
                              ],
                            ).createShader(b),
                            child: Text(
                              "${product.price} so'm",
                              style: AppTextStyles.displayMedium.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (product.oldPrice != null) ...[
                            const SizedBox(width: 10),
                            Text(
                              "${product.oldPrice} so'm",
                              style: AppTextStyles.priceOld,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Text(
                        product.description,
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 16),

                      // Colors
                      Text('Rang', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(
                          product.colors.length,
                          (i) => GestureDetector(
                            onTap: () => setState(() => _selectedColor = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 34,
                              height: 34,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: product.colors[i],
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedColor == i
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: _selectedColor == i ? 2.5 : 1,
                                ),
                                boxShadow: _selectedColor == i
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Sizes
                      if (product.sizes != null) ...[
                        const SizedBox(height: 16),
                        Text("O'lcham", style: AppTextStyles.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(
                            product.sizes!.length,
                            (i) => GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedSize = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedSize == i
                                      ? AppColors.textPrimary
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusM,
                                  ),
                                  border: Border.all(
                                    color: _selectedSize == i
                                        ? AppColors.textPrimary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  product.sizes![i],
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: _selectedSize == i
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Feature chips
                      const Row(
                        children: [
                          _FeatureChip(
                            icon: Icons.local_shipping_outlined,
                            label: 'Bepul yetkazib berish',
                          ),
                          SizedBox(width: 8),
                          _FeatureChip(
                            icon: Icons.verified_outlined,
                            label: '1 yil kafolat',
                          ),
                          SizedBox(width: 8),
                          _FeatureChip(
                            icon: Icons.refresh_rounded,
                            label: '14 kun qaytarish',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Related products
                      Text(
                        "Shunga o'xshash",
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 250,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: related.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, i) => SizedBox(
                            width: 165,
                            child: ProductCard(product: related[i]),
                          ),
                        ),
                      ),

                      const SizedBox(height: 110),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
              decoration: BoxDecoration(
                color: AppColors.background.withOpacity(0.95),
                border: const Border(
                  top: BorderSide(color: AppColors.border, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusXL,
                      ),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _QtyButton(
                          icon: Icons.remove,
                          onTap: () =>
                              setState(() => _qty = (_qty - 1).clamp(1, 99)),
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '$_qty',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.titleLarge,
                          ),
                        ),
                        _QtyButton(
                          icon: Icons.add,
                          onTap: () => setState(() => _qty++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.gradientStart,
                            AppColors.gradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusXL,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusXL,
                          ),
                          onTap: () {},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Savatga qo'shish",
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: iconColor ?? AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        ),
        child: Icon(
          icon,
          size: 18,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
