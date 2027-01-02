import 'package:flutter/material.dart';
import '../../core/shopify_client.dart';
import '../../core/store_state.dart';

class CollectionProductsScreen extends StatefulWidget {
  final String title;
  final String handle;

  const CollectionProductsScreen({
    super.key,
    required this.title,
    required this.handle,
  });

  @override
  State<CollectionProductsScreen> createState() =>
      _CollectionProductsScreenState();
}

class _CollectionProductsScreenState extends State<CollectionProductsScreen> {
  static const Color royalPlum = Color(0xFF531954);
  static const Color warmGold = Color(0xFFC49A45);
  static const Color softCream = Color(0xFFFAF7FA);

  final ShopifyClient _client = ShopifyClient();
  late Future<List<StorefrontProduct>> _future;

  @override
  void initState() {
    super.initState();
    _future = _client.fetchCollectionProducts(widget.handle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softCream,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: royalPlum,
        foregroundColor: Colors.white,
        actions: [
          AnimatedBuilder(
            animation: StoreState.instance,
            builder: (context, _) {
              final count = StoreState.instance.cartCount;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    onPressed: () => showStoreBagSheet(context, initialTab: 0),
                  ),
                  if (count > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: warmGold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<StorefrontProduct>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: royalPlum),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Failed to load products:\n${snapshot.error}'),
            );
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const Center(child: Text('No products in this collection.'));
          }

          return AnimatedBuilder(
            animation: StoreState.instance,
            builder: (context, _) {
              final state = StoreState.instance;
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final p = items[index];
                  final wishlisted = state.isWishlisted(p.id);
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: warmGold.withValues(alpha: 0.35),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              p.imageUrl != null
                                  ? Image.network(
                                      p.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const ColoredBox(
                                            color: Color(0xFFF2EBF2),
                                            child: Icon(
                                              Icons.image_not_supported,
                                            ),
                                          ),
                                    )
                                  : const ColoredBox(
                                      color: Color(0xFFF2EBF2),
                                      child: Icon(Icons.image_not_supported),
                                    ),
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.availableForSale
                                        ? Colors.white.withValues(alpha: 0.92)
                                        : Colors.black87,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    p.availableForSale ? 'In Stock' : 'Sold Out',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: p.availableForSale
                                          ? royalPlum
                                          : Colors.white,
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
                                    onTap: () => state.toggleWishlist(p),
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Icon(
                                        wishlisted
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 18,
                                        color: royalPlum,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (p.priceAmount != null)
                                    Text(
                                      '${p.currencyCode ?? ''} ${p.priceAmount}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: royalPlum,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  if (p.compareAtAmount != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      p.compareAtAmount!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.black45,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: p.availableForSale
                                      ? () {
                                          state.addToCart(p);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).hideCurrentSnackBar();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Added ${p.title} to cart',
                                              ),
                                              duration: const Duration(
                                                seconds: 1,
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    size: 15,
                                  ),
                                  label: const Text(
                                    'Add to Cart',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: royalPlum,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
