import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/shopify_client.dart';
import '../../core/store_state.dart';
import '../../widgets/poshtikam_header.dart';

class ProductDetailScreen extends StatefulWidget {
  final StorefrontProduct product;
  final String? breadcrumbCollection;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.breadcrumbCollection,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImage = 0;
  int? _selectedVariant;
  int _quantity = 1;

  List<String> get _gallery {
    if (widget.product.images.isNotEmpty) return widget.product.images;
    if (widget.product.imageUrl != null) return [widget.product.imageUrl!];
    return const [];
  }

  bool get _hasMultipleVariants => widget.product.variants.length > 1;

  ProductVariantOption? get _activeVariant {
    final variants = widget.product.variants;
    if (variants.isEmpty) return null;
    if (_selectedVariant != null) {
      return variants[_selectedVariant!.clamp(0, variants.length - 1)];
    }
    return variants.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final variant = _activeVariant;
    final price = variant?.priceAmount ?? p.priceAmount ?? '0.00';
    final compareAt = variant?.compareAtAmount ?? p.compareAtAmount;
    final available = variant?.availableForSale ?? p.availableForSale;
    final needsOptionSelection = _hasMultipleVariants && _selectedVariant == null;

    return Scaffold(
      appBar: const PoshtikamHeader(showBack: true),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                const Icon(Icons.home_outlined, size: 16, color: Colors.black87),
                if ((widget.breadcrumbCollection ?? '').isNotEmpty) ...[
                  const SizedBox(width: 8),
                  const Text('|', style: TextStyle(color: PoshtikamTheme.dividerGrey)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.breadcrumbCollection!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: Colors.black87),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                const Text('|', style: TextStyle(color: PoshtikamTheme.dividerGrey)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: PoshtikamTheme.surfaceGrey,
                child: AspectRatio(
                  aspectRatio: 0.92,
                  child: _gallery.isEmpty
                      ? const Icon(Icons.image_not_supported_outlined, size: 40)
                      : PageView.builder(
                          itemCount: _gallery.length,
                          onPageChanged: (i) => setState(() => _selectedImage = i),
                          itemBuilder: (_, i) => Image.network(
                            _gallery[i],
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_not_supported_outlined,
                              size: 40,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
          if (_gallery.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_gallery.length, (i) {
                  final active = i == _selectedImage;
                  return Container(
                    width: active ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: active
                          ? PoshtikamTheme.accentPurple
                          : PoshtikamTheme.dividerGrey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 6),
            child: Text(
              'VENDOR: POSHTIKAM',
              style: TextStyle(
                fontSize: 11.5,
                letterSpacing: 0.8,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              p.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Icon(Icons.star, size: 16, color: Color(0xFFD9A441)),
                Icon(Icons.star, size: 16, color: Color(0xFFD9A441)),
                Icon(Icons.star, size: 16, color: Color(0xFFD9A441)),
                Icon(Icons.star, size: 16, color: Color(0xFFD9A441)),
                Icon(Icons.star_border, size: 16, color: Color(0xFFD9A441)),
                SizedBox(width: 8),
                Text(
                  '0 Reviews',
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Rs. $price',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: PoshtikamTheme.accentPurple,
                  ),
                ),
                if (compareAt != null) ...[
                  const SizedBox(width: 10),
                  Text(
                    'Rs. $compareAt',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black45,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: Text(
              'Taxes included.',
              style: TextStyle(fontSize: 12.5, color: Colors.black87),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Shipping',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PoshtikamTheme.accentPurple,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(
                    text: ' calculated at checkout.',
                    style: TextStyle(fontSize: 12.5, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        '10',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'People are currently viewing this',
                  style: TextStyle(fontSize: 13.5, color: Colors.black87),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  available ? Icons.check_circle : Icons.cancel,
                  size: 18,
                  color: available
                      ? PoshtikamTheme.actionGreen
                      : PoshtikamTheme.saleRed,
                ),
                const SizedBox(width: 8),
                Text(
                  available ? 'In stock!' : 'Sold Out',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: available
                        ? PoshtikamTheme.actionGreen
                        : PoshtikamTheme.saleRed,
                  ),
                ),
              ],
            ),
          ),
          if (p.variants.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Text(
                'Size:',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(p.variants.length, (i) {
                    final v = p.variants[i];
                    final selected = _selectedVariant == i;
                    return Padding(
                      padding: EdgeInsets.only(
                        right: i == p.variants.length - 1 ? 0 : 8,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                        onTap: () => setState(() {
                          _selectedVariant = i;
                          _quantity = 1;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? PoshtikamTheme.accentPurple
                                    .withValues(alpha: 0.08)
                                : Colors.white,
                            borderRadius:
                                BorderRadius.circular(PoshtikamTheme.radius),
                            border: Border.all(
                              color: selected
                                  ? PoshtikamTheme.accentPurple
                                  : PoshtikamTheme.borderGrey,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: Text(
                            v.title.toUpperCase(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? PoshtikamTheme.accentPurple
                                  : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: PoshtikamTheme.borderGrey),
                borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () => setState(() {
                      if (_quantity > 1) _quantity -= 1;
                    }),
                  ),
                  Text(
                    '$_quantity',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => _quantity += 1),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: (!available || needsOptionSelection)
                          ? null
                          : () {
                              final chosen = StorefrontProduct(
                                id: p.id,
                                title: variant != null &&
                                        variant.title != 'Default Title'
                                    ? '${p.title} (${variant.title})'
                                    : p.title,
                                handle: p.handle,
                                description: p.description,
                                images: p.images,
                                variants: p.variants,
                                variantId: variant?.id ?? p.variantId,
                                imageUrl: p.imageUrl,
                                priceAmount: price,
                                compareAtAmount: compareAt,
                                currencyCode: p.currencyCode,
                                availableForSale: available,
                              );
                              for (var i = 0; i < _quantity; i++) {
                                StoreState.instance.addToCart(chosen);
                              }
                              showStoreBagSheet(context, initialTab: 0);
                            },
                      child: Text(
                        !available
                            ? 'Sold Out'
                            : needsOptionSelection
                                ? 'Select The Options Above'
                                : 'Add to Cart · Rs. $price',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedBuilder(
                  animation: StoreState.instance,
                  builder: (_, __) {
                    final saved = StoreState.instance.isWishlisted(p.id);
                    return Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: PoshtikamTheme.surfaceGrey,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          saved ? Icons.favorite : Icons.favorite_border,
                          color: PoshtikamTheme.accentPurple,
                        ),
                        onPressed: () => StoreState.instance.toggleWishlist(p),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (p.description.isNotEmpty) ...[
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                p.description,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.6,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
