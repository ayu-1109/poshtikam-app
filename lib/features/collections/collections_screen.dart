import 'package:flutter/material.dart';
import '../../core/shopify_client.dart';
import '../../core/store_state.dart';
import 'collection_products_screen.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  static const Color royalPlum = Color(0xFF531954);
  static const Color warmGold = Color(0xFFC49A45);
  static const Color softCream = Color(0xFFFAF7FA);

  final ShopifyClient _client = ShopifyClient();
  late Future<List<StorefrontCollection>> _future;

  @override
  void initState() {
    super.initState();
    _future = _client.fetchCollections(first: 50);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _client.fetchCollections(first: 50);
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softCream,
      appBar: AppBar(
        title: const Text('Collections'),
        backgroundColor: royalPlum,
        foregroundColor: Colors.white,
        actions: [
          AnimatedBuilder(
            animation: StoreState.instance,
            builder: (context, _) {
              final state = StoreState.instance;
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite_border),
                    tooltip: 'Wishlist',
                    onPressed: () => showStoreBagSheet(context, initialTab: 1),
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_bag_outlined),
                        tooltip: 'Cart',
                        onPressed: () =>
                            showStoreBagSheet(context, initialTab: 0),
                      ),
                      if (state.cartCount > 0)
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
                              '${state.cartCount}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<StorefrontCollection>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: royalPlum),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load collections:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final collections = (snapshot.data ?? const [])
              .where((c) => c.handle.isNotEmpty)
              .toList();

          if (collections.isEmpty) {
            return const Center(child: Text('No collections found.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: royalPlum,
            child: GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.92,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: collections.length,
              itemBuilder: (context, index) {
                final col = collections[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CollectionProductsScreen(
                          title: col.title,
                          handle: col.handle,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: warmGold.withValues(alpha: 0.45),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: royalPlum.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: col.imageUrl != null
                              ? Image.network(
                                  col.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const ColoredBox(
                                    color: Color(0xFFF2EBF2),
                                    child: Icon(
                                      Icons.collections_bookmark_outlined,
                                      color: royalPlum,
                                      size: 36,
                                    ),
                                  ),
                                )
                              : const ColoredBox(
                                  color: Color(0xFFF2EBF2),
                                  child: Icon(
                                    Icons.collections_bookmark_outlined,
                                    color: royalPlum,
                                    size: 36,
                                  ),
                                ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          color: Colors.white,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  col.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: Color(0xFF1F1620),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: royalPlum,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
