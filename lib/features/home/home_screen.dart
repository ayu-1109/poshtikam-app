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
    final rawCollections = await _client.fetchCollections(first: 25);
    final valid = rawCollections.where((c) {
      final handle = c.handle.trim().toLowerCase();
      final title = c.title.trim().toLowerCase();
      return handle.isNotEmpty &&
          handle != 'home-page' &&
          handle != 'frontpage' &&
          title != 'home page';
    }).toList();

    List<StorefrontProduct> bestsellers = const [];
    String? errorMsg;

    for (final col in valid) {
      try {
        final items = await _client.fetchCollectionProducts(col.handle, first: 8);
        if (items.isNotEmpty) {
          bestsellers = items;
          break;
        }
      } catch (e) {
        errorMsg = e.toString();
      }
    }

    if (bestsellers.isEmpty && valid.isEmpty) {
      try {
        bestsellers = await _client.searchProducts('a', first: 8);
      } catch (e) {
        errorMsg = e.toString();
      }
    }

    return _HomePayload(
      collections: valid,
      bestsellers: bestsellers,
      errorMessage: bestsellers.isEmpty ? errorMsg : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 700 ? 3 : 2;
    final aspectRatio = width >= 700 ? 0.74 : 0.66;

    return Scaffold(
      appBar: PoshtikamHeader(onSearchTap: widget.onOpenSearch),
      body: FutureBuilder<_HomePayload>(
        future: _future,
        builder: (context, snapshot) {
          final collections = snapshot.data?.collections ?? const [];
          final bestsellers = snapshot.data?.bestsellers ?? const [];
          final errorMsg = snapshot.data?.errorMessage;

          return RefreshIndicator(
            color: PoshtikamTheme.accentPurple,
            onRefresh: () async {
              setState(() => _future = _loadHome());
              await _future;
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFFC49A45),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: const Text(
                    'FLAT Rs. 150 OFF FIRST ORDER · USE CODE: POSHTI150',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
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
                          height: width >= 700 ? 220 : 175,
                          width: double.infinity,
                          child: _heroImage(collections),
                        ),
                        Container(
                          height: width >= 700 ? 220 : 175,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'ROASTED NUTS & DATES',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Festive Gourmet Collections',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: PoshtikamTheme.accentPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                onPressed: widget.onOpenCollections,
                                child: const Text(
                                  'Shop Now',
                                  style: TextStyle(fontSize: 12.5),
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
                          fontSize: 15.5,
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
                  height: 104,
                  child: collections.isEmpty
                      ? const Center(
                          child: Text(
                            'Loading categories...',
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      : ListView.separated(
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
                                width: 112,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    PoshtikamTheme.radius,
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (col.imageUrl != null)
                                        Image.network(
                                          col.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const ColoredBox(
                                            color: Color(0xFF4A204E),
                                            child: Icon(
                                              Icons.image_not_supported_outlined,
                                              color: Colors.white54,
                                            ),
                                          ),
                                        )
                                      else
                                        const ColoredBox(
                                          color: Color(0xFF4A204E),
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
                  padding: EdgeInsets.fromLTRB(12, 18, 12, 8),
                  child: Text(
                    'Bestsellers',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                  ),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: PoshtikamTheme.accentPurple,
                      ),
                    ),
                  )
                else if (bestsellers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: PoshtikamTheme.surfaceGrey,
                        borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                      ),
                      child: Text(
                        errorMsg != null
                            ? 'Could not load products: $errorMsg'
                            : 'No products returned from Shopify yet. Pull down to retry.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12.5, color: Colors.black87),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: aspectRatio,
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

  Widget _heroImage(List<StorefrontCollection> collections) {
    final withImg = collections.where((c) => (c.imageUrl ?? '').isNotEmpty);
    if (withImg.isEmpty) {
      return const ColoredBox(color: Color(0xFF2B0B30));
    }
    return Image.network(
      withImg.first.imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF2B0B30)),
    );
  }
}

class _HomePayload {
  final List<StorefrontCollection> collections;
  final List<StorefrontProduct> bestsellers;
  final String? errorMessage;

  const _HomePayload({
    required this.collections,
    required this.bestsellers,
    this.errorMessage,
  });
}
