import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/shopify_client.dart';
import '../../widgets/poshtikam_header.dart';
import 'collection_products_screen.dart';

class CollectionsScreen extends StatefulWidget {
  final VoidCallback onOpenSearch;

  const CollectionsScreen({super.key, required this.onOpenSearch});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  final ShopifyClient _client = ShopifyClient();
  late Future<List<StorefrontCollection>> _future;

  @override
  void initState() {
    super.initState();
    _future = _client.fetchCollections(first: 50);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PoshtikamHeader(onSearchTap: widget.onOpenSearch),
      body: FutureBuilder<List<StorefrontCollection>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: PoshtikamTheme.accentPurple),
            );
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final cols = (snapshot.data ?? const [])
              .where((c) => c.handle.isNotEmpty)
              .toList();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.9,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: cols.length,
            itemBuilder: (_, i) {
              final col = cols[i];
              return InkWell(
                borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CollectionProductsScreen(
                      title: col.title,
                      handle: col.handle,
                    ),
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: PoshtikamTheme.backgroundWhite,
                    borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                    border: Border.all(color: PoshtikamTheme.dividerGrey),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: col.imageUrl != null
                            ? Image.network(col.imageUrl!, fit: BoxFit.cover)
                            : const ColoredBox(color: PoshtikamTheme.surfaceGrey),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          col.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
