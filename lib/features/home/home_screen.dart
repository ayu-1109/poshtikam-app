import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/shopify_client.dart';
import '../../widgets/poshtikam_header.dart';
import '../../widgets/product_card.dart';
import '../collections/collection_products_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenCollections;
  final VoidCallback onOpenSearch;

  const HomeScreen({
    super.key,
    required this.onOpenCollections,
    required this.onOpenSearch,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ShopifyClient _client = ShopifyClient();
  late Future<_HomePayload> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadHome();
  }

  Future<_HomePayload> _loadHome() async {
    final collections = await _client.fetchCollections(first: 20);
    final valid = collections.where((c) => c.handle.isNotEmpty).toList();
    List<StorefrontProduct> bestsellers = const [];
    if (valid.isNotEmpty) {
      try {
        bestsellers = await _client.fetchCollectionProducts(
          valid.first.handle,
          first: 8,
        );
      } catch (_) {
        bestsellers = const [];
      }
    }
    return _HomePayload(collections: valid, bestsellers: bestsellers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PoshtikamHeader(onSearchTap: widget.onOpenSearch),
      body: FutureBuilder<_HomePayload>(
        future: _future,
        builder: (context, snapshot) {
          final collections = snapshot.data?.collections ?? const [];
          final bestsellers = snapshot.data?.bestsellers ?? const [];

          return RefreshIndicator(
            color: PoshtikamTheme.accentPurple,
            onRefresh: () async {
              setState(() => _future = _loadHome());
              await _future;
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                Container(
                  width: double.infinity,
                  color: PoshtikamTheme.accentPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: const Text(
                    'FLAT Rs. 150 OFF FIRST ORDER · USE CODE: POSHTI150',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                    child: Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        SizedBox(
                          height: 175,
                          width: double.infinity,
                          child: collections.isNotEmpty &&
                                  collections.first.imageUrl != null
                              ? Image.network(
                                  collections.first.imageUrl!,
                                  fit: BoxFit.cover,
                                )
                              : const ColoredBox(color: Color(0xFF2B0B30)),
                        ),
                        Container(
                          height: 175,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'ROASTED NUTS & DATES',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Festive Gourmet Collections',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: PoshtikamTheme.accentPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                onPressed: widget.onOpenCollections,
                                child: const Text(
                                  'Shop Now',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Shop by Category',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onOpenCollections,
                        child: const Text(
                          'View All',
                          style: TextStyle(color: PoshtikamTheme.accentPurple),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: collections.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final col = collections[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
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
                        child: SizedBox(
                          width: 106,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              PoshtikamTheme.radius,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                col.imageUrl != null
                                    ? Image.network(
                                        col.imageUrl!,
                                        fit: BoxFit.cover,
                                      )
                                    : const ColoredBox(
                                        color: PoshtikamTheme.surfaceGrey,
                                      ),
                                Container(color: Colors.black38),
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      col.title,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 16, 12, 8),
                  child: Text(
                    'Bestsellers',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: PoshtikamTheme.accentPurple,
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.66,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: bestsellers.length,
                    itemBuilder: (_, i) =>
                        WokieeProductCard(product: bestsellers[i]),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomePayload {
  final List<StorefrontCollection> collections;
  final List<StorefrontProduct> bestsellers;

  const _HomePayload({required this.collections, required this.bestsellers});
}
