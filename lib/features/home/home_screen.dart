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

    List<StorefrontProduct> featured = const [];
    for (final col in valid) {
      try {
        final items = await _client.fetchCollectionProducts(col.handle, first: 6);
        if (items.isNotEmpty) {
          featured = items;
          break;
        }
      } catch (_) {}
    }

    return _HomePayload(collections: valid, featured: featured);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 700 ? 3 : 2;

    return Scaffold(
      appBar: PoshtikamHeader(onSearchTap: widget.onOpenSearch),
      body: FutureBuilder<_HomePayload>(
        future: _future,
        builder: (context, snapshot) {
          final collections = snapshot.data?.collections ?? const [];
          final featured = snapshot.data?.featured ?? const [];
          final heroCol = collections.cast<StorefrontCollection?>().firstWhere(
                (c) => (c?.imageUrl ?? '').isNotEmpty,
                orElse: () => null,
              );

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
                  color: PoshtikamTheme.promoBeige,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: const Text(
                    'Enjoy Rs. 150 off your first order · Code: POSHTI150',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: PoshtikamTheme.surfaceGrey,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          SizedBox(
                            height: width >= 700 ? 230 : 185,
                            width: double.infinity,
                            child: heroCol?.imageUrl != null
                                ? Image.network(
                                    heroCol!.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const ColoredBox(
                                      color: PoshtikamTheme.surfaceGrey,
                                    ),
                                  )
                                : const ColoredBox(color: PoshtikamTheme.surfaceGrey),
                          ),
                          Container(
                            height: width >= 700 ? 230 : 185,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.92),
                                  Colors.white.withValues(alpha: 0.55),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: SizedBox(
                              width: width * 0.52,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'ROASTED NUTS & DATES',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      letterSpacing: 0.8,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Festive Gourmet Collections',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: PoshtikamTheme.textBlack,
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: PoshtikamTheme.borderGrey,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: widget.onOpenCollections,
                                    child: const Text('Shop Now'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Shop by Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
                  height: 98,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: collections.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (_, i) {
                      final col = collections[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(40),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CollectionProductsScreen(
                              title: col.title,
                              handle: col.handle,
                            ),
                          ),
                        ),
                        child: SizedBox(
                          width: 68,
                          child: Column(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: PoshtikamTheme.dividerGrey,
                                  ),
                                ),
                                child: ClipOval(
                                  child: col.imageUrl != null
                                      ? Image.network(
                                          col.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const ColoredBox(
                                            color: PoshtikamTheme.surfaceGrey,
                                          ),
                                        )
                                      : const ColoredBox(
                                          color: PoshtikamTheme.surfaceGrey,
                                        ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                col.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: Text(
                    'Featured Products',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(28),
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
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: featured.length,
                    itemBuilder: (_, i) =>
                        WokieeProductCard(product: featured[i]),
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
  final List<StorefrontProduct> featured;

  const _HomePayload({required this.collections, required this.featured});
}
