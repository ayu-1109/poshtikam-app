import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/shopify_client.dart';
import '../core/store_state.dart';

class WokieeProductCard extends StatelessWidget {
  final StorefrontProduct product;

  const WokieeProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: StoreState.instance,
      builder: (context, _) {
        final state = StoreState.instance;
        final wishlisted = state.isWishlisted(product.id);
        final qty = state.quantityInCart(product.id);
        final isOnSale = product.compareAtAmount != null;

        return Container(
          decoration: BoxDecoration(
            color: PoshtikamTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
            border: Border.all(color: PoshtikamTheme.dividerGrey),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1.0,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    product.imageUrl != null
                        ? Image.network(
                            product.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const ColoredBox(
                              color: PoshtikamTheme.surfaceGrey,
                              child: Icon(Icons.image_not_supported),
                            ),
                          )
                        : const ColoredBox(
                            color: PoshtikamTheme.surfaceGrey,
                            child: Icon(Icons.image_not_supported),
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
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => state.toggleWishlist(product),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              wishlisted
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18,
                              color: PoshtikamTheme.accentPurple,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                          height: 1.25,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            'Rs. ${product.priceAmount ?? '0'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          if (isOnSale) ...[
                            const SizedBox(width: 6),
                            Text(
                              'Rs. ${product.compareAtAmount}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (!product.availableForSale)
                        Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: PoshtikamTheme.surfaceGrey,
                            borderRadius: BorderRadius.circular(
                              PoshtikamTheme.radius,
                            ),
                          ),
                          child: const Text(
                            'Sold Out',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        )
                      else if (qty == 0)
                        SizedBox(
                          width: double.infinity,
                          height: 34,
                          child: ElevatedButton(
                            onPressed: () => state.addToCart(product),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              '+ Add',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: PoshtikamTheme.actionGreen,
                            borderRadius: BorderRadius.circular(
                              PoshtikamTheme.radius,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.remove,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                onPressed: () =>
                                    state.updateQuantity(product.id, -1),
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                onPressed: () =>
                                    state.updateQuantity(product.id, 1),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
