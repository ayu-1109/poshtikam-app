import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/shopify_client.dart';
import '../../widgets/poshtikam_header.dart';
import '../../widgets/product_card.dart';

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
      appBar: const PoshtikamHeader(showBack: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<StorefrontProduct>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: PoshtikamTheme.accentPurple,
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final items = snapshot.data ?? const [];
                if (items.isEmpty) {
                  return const Center(child: Text('No products found.'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) => WokieeProductCard(product: items[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
