import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';
import '../../shared/mock_catalog.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onOpenCollections;

  const HomeScreen({super.key, required this.onOpenCollections});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [PoshtikamColors.royalPlum, PoshtikamColors.royalPlumDark],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'POSHTIKAM · BILASPUR',
                style: TextStyle(color: PoshtikamColors.warmGold, fontSize: 11, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Dates, Nuts & Superfoods',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Free shipping on orders over ₹1,999/- · Shop with Reels',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: PoshtikamColors.warmGold,
                  foregroundColor: PoshtikamColors.royalPlumDark,
                ),
                onPressed: onOpenCollections,
                child: const Text('Explore 14 Collections'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_offer, color: PoshtikamColors.royalPlum),
            title: Text(
              state.firstOrderOfferClaimed
                  ? 'FIRST150 applied (-₹150)'
                  : '₹150/- Off On First Order',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: FilledButton.tonal(
              onPressed: state.firstOrderOfferClaimed
                  ? null
                  : () => ref.read(appStateProvider.notifier).claimFirstOrderOffer(),
              child: Text(state.firstOrderOfferClaimed ? 'Applied' : 'Claim'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Featured Catalog', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...MockCatalog.products.map((product) {
          final isWishlisted = state.wishlistIds.contains(product.id);
          final baseVariant = product.variants.first;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${product.badge} · ★ ${product.rating} · Rs. ${baseVariant.price.toStringAsFixed(2)}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: PoshtikamColors.royalPlum,
                    ),
                    onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(product.id),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: () => context.push('/product/${product.handle}'),
            ),
          );
        }),
      ],
    );
  }
}
