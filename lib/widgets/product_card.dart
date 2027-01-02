import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/shopify_client.dart';
import '../core/store_state.dart';
import '../features/product/product_detail_screen.dart';

class WokieeProductCard extends StatelessWidget {
  final StorefrontProduct product;
  final String? breadcrumbCollection;

  const WokieeProductCard({
    super.key,
    required this.product,
    this.breadcrumbCollection,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: StoreState.instance,
      builder: (context, _) {
        final state = StoreState.instance;
        final wishlisted = state.isWishlisted(product.id);
        final qty = state.quantityInCart(product.id);
        final isOnSale = product.compareAtAmount != null;
        final packLabel = product.variants.isNotEmpty &&
                product.variants.first.title != 'Default Title'
            ? product.variants.first.title
            : null;

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                product: product,
                breadcrumbCollection: breadcrumbCollection,
              ),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: PoshtikamTheme.backgroundWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PoshtikamTheme.dividerGrey),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    color: PoshtikamTheme.surfaceGrey,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        product.imageUrl != null
                            ? Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.black38,
                                ),
                              )
                            : const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.black38,
                              ),
                        if (!product.availableForSale || isOnSale)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: !product.availableForSale
                                    ? Colors.black87
                                    : PoshtikamTheme.saleRed,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                !product.availableForSale ? 'Sold Out' : 'SALE',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => state.toggleWishlist(product),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                wishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 17,
                                color: PoshtikamTheme.accentPurple,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        packLabel != null
                            ? '${product.title} ($packLabel)'
                            : product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Rs. ${product.priceAmount ?? '0'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (!product.availableForSale)
                            const Text(
                              'Sold Out',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else if (qty == 0)
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => state.addToCart(product),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: PoshtikamTheme.surfaceGrey,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: PoshtikamTheme.dividerGrey,
                                  ),
                                ),
                                child: const Text(
                                  '+ Add to Cart',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: PoshtikamTheme.accentPurple,
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              decoration: BoxDecoration(
                                color: PoshtikamTheme.accentPurple,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        state.updateQuantity(product.id, -1),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      child: Icon(
                                        Icons.remove,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$qty',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        state.updateQuantity(product.id, 1),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      child: Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
