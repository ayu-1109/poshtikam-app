import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';
import '../../shared/mock_catalog.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String handle;

  const ProductDetailScreen({super.key, required this.handle});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _variantIndex = 0;

  @override
  Widget build(BuildContext context) {
    final product = MockCatalog.products.firstWhere(
      (p) => p.handle == widget.handle,
      orElse: () => MockCatalog.products.first,
    );
    final variant = product.variants[_variantIndex];
    final isWishlisted = ref.watch(appStateProvider).wishlistIds.contains(product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: PoshtikamColors.royalPlum,
            ),
            onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(product.id),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              final uri = Uri.parse(
                'https://wa.me/?text=${Uri.encodeComponent('Check out ${product.title} on Poshtikam: https://poshtikam.com/products/${product.handle}')}',
              );
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 190,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PoshtikamColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Shopify Media: ${product.mediaUrls.first}',
              style: const TextStyle(color: PoshtikamColors.royalPlum, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Rs. ${variant.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: PoshtikamColors.royalPlum,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(product.description),
          const SizedBox(height: 16),
          const Text('Pack Size', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: List.generate(product.variants.length, (i) {
              final v = product.variants[i];
              return ChoiceChip(
                label: Text('${v.label} · Rs. ${v.price.toInt()}'),
                selected: i == _variantIndex,
                onSelected: (_) => setState(() => _variantIndex = i),
              );
            }),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.eco_outlined, color: PoshtikamColors.royalPlum),
              title: const Text('Nutrition & Quality'),
              subtitle: Text(product.nutritionSummary),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: (!product.inStock || !variant.available)
                ? null
                : () {
                    ref.read(appStateProvider.notifier).addToCart(product, variant);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Added ${product.title} (${variant.label}) to cart')),
                    );
                  },
            child: Text((product.inStock && variant.available) ? 'Add to Cart' : 'Sold Out'),
          ),
        ],
      ),
    );
  }
}
