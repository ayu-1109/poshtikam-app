import 'package:flutter/material.dart';
import '../../core/shopify_client.dart';
import '../../core/store_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color royalPlum = Color(0xFF531954);
  static const Color warmGold = Color(0xFFC49A45);
  static const Color softCream = Color(0xFFFAF7FA);

  final ShopifyClient _client = ShopifyClient();
  final TextEditingController _controller = TextEditingController();

  bool _loading = false;
  String? _error;
  List<StorefrontProduct> _results = const [];

  static const List<String> _suggestions = [
    'Gud Chana',
    'Almonds',
    'Dates',
    'Chocolate',
  ];

  String _normalizeQuery(String input) {
    final lower = input.trim().toLowerCase();
    if (lower == 'guruchana' || lower == 'guru chana' || lower == 'gudchana') {
      return 'Gud Chana';
    }
    return input.trim();
  }

  Future<void> _runSearch(String raw) async {
    final query = _normalizeQuery(raw);
    if (query.isEmpty) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      var items = await _client.searchProducts(query);
      if (items.isEmpty && !query.endsWith('*')) {
        items = await _client.searchProducts('title:$query*');
      }
      if (!mounted) return;
      setState(() {
        _results = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softCream,
      appBar: AppBar(
        title: const Text('Search'),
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _runSearch,
              decoration: InputDecoration(
                hintText: 'Search products (e.g. Gud Chana, Almonds)',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: royalPlum),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: royalPlum),
                  onPressed: () => _runSearch(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: warmGold.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final chip = _suggestions[i];
                return ActionChip(
                  label: Text(chip),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: warmGold.withValues(alpha: 0.45)),
                  onPressed: () {
                    _controller.text = chip;
                    _runSearch(chip);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          if (_loading)
            const Expanded(
              child: Center(child: CircularProgressIndicator(color: royalPlum)),
            )
          else if (_error != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Search error:\n$_error'),
              ),
            )
          else if (_results.isEmpty)
            const Expanded(
              child: Center(child: Text('Search for a product in Shopify.')),
            )
          else
            Expanded(
              child: AnimatedBuilder(
                animation: StoreState.instance,
                builder: (context, _) {
                  final state = StoreState.instance;
                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.58,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final p = _results[index];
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
                                    top: 6,
                                    right: 6,
                                    child: Material(
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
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
                                  if (p.priceAmount != null)
                                    Text(
                                      '${p.currencyCode ?? ''} ${p.priceAmount}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: royalPlum,
                                        fontSize: 13.5,
                                      ),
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
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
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
              ),
            ),
        ],
      ),
    );
  }
}
