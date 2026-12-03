import 'package:deux_lapins/core/theme/app_theme.dart';
import 'package:deux_lapins/core/theme/app_typography.dart';
import 'package:deux_lapins/features/products/domain/models/product.dart';
import 'package:deux_lapins/features/products/presentation/viewmodels/catalog_view_model.dart';
import 'package:deux_lapins/features/products/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RelatedProductsSection extends ConsumerWidget {
  const RelatedProductsSection({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogViewModelProvider);

    final related = catalog.recommendationsFor(
      product,
      sameCategoryOnly: true,
    );

    final hasRelated = related.isNotEmpty;

    final products = hasRelated
        ? related
        : catalog.recommendationsFor(
      product,
      sameCategoryOnly: false,
    );

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final mobile = width < 600;

        final columns = width >= 880
            ? 4
            : width >= 600
            ? 3
            : width >= 280
            ? 2
            : 1;

        final spacing = mobile ? 12.0 : 18.0;

        final itemWidth =
            (width - spacing * (columns - 1)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: mobile ? 42 : 64),
            const Divider(height: 1),
            SizedBox(height: mobile ? 24 : 32),
            Text(
              'DISCOVER MORE',
              style: AppTypography.label(
                fontSize: 10,
                letterSpacing: 1.6,
                color: AppTheme.muted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              hasRelated
                  ? 'You May Also Like'
                  : 'More to Explore',
              style: AppTypography.serif(
                fontSize: mobile ? 32 : 42,
                height: 1.05,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              hasRelated
                  ? '같은 카테고리의 다른 상품을 만나보세요.'
                  : '함께 둘러보기 좋은 다른 상품을 만나보세요.',
              style: AppTypography.body(
                fontSize: 13,
                height: 1.5,
                color: AppTheme.muted,
              ),
            ),
            SizedBox(height: mobile ? 20 : 28),
            GridView.builder(
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: mobile ? 24 : 32,
                mainAxisExtent: itemWidth * 1.25 + 110,
              ),
              itemBuilder: (context, index) {
                final item = products[index];

                return ProductCard(
                  key: ValueKey(item.id),
                  product: item,
                );
              },
            ),
          ],
        );
      },
    );
  }
}