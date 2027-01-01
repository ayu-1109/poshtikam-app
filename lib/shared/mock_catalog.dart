class ProductVariant {
  final String id;
  final String label;
  final double price;
  final bool available;

  const ProductVariant({
    required this.id,
    required this.label,
    required this.price,
    this.available = true,
  });
}

class ProductItem {
  final String id;
  final String handle;
  final String title;
  final String collectionHandle;
  final String category;
  final String description;
  final String nutritionSummary;
  final double rating;
  final int reviewCount;
  final String badge;
  final bool inStock;
  final List<String> mediaUrls;
  final List<ProductVariant> variants;

  const ProductItem({
    required this.id,
    required this.handle,
    required this.title,
    required this.collectionHandle,
    required this.category,
    required this.description,
    required this.nutritionSummary,
    required this.rating,
    required this.reviewCount,
    required this.badge,
    this.inStock = true,
    required this.mediaUrls,
    required this.variants,
  });
}

class CollectionItem {
  final String handle;
  final String title;
  final String subtitle;

  const CollectionItem({
    required this.handle,
    required this.title,
    required this.subtitle,
  });
}

class MockCatalog {
  static const List<CollectionItem> collections = [
    CollectionItem(handle: 'premium-nuts', title: 'Premium Nuts', subtitle: 'Cashews, almonds & pistachios'),
    CollectionItem(handle: 'dry-fruits', title: 'Dry Fruits', subtitle: 'Anjeer, apricots & raisins'),
    CollectionItem(handle: 'spices-saffron', title: 'Spices & Saffron', subtitle: 'Aromatic kitchen staples'),
    CollectionItem(handle: 'breakfast-mixes', title: 'Breakfast & Healthy Mixes', subtitle: 'Morning bowls & granola'),
    CollectionItem(handle: 'seeds-super-seeds', title: 'Seeds & Super Seeds', subtitle: 'Pumpkin, chia & flax'),
    CollectionItem(handle: 'berries-exotic-fruits', title: 'Berries & Exotic Fruits', subtitle: 'Kiwi, mango & cranberries'),
    CollectionItem(handle: 'chocolates-delights', title: 'Chocolates & Chocolate Delights', subtitle: 'Trufffles, dates & chews'),
    CollectionItem(handle: 'flavoured-masala-dry-fruits', title: 'Flavoured & Masala Dry Fruits', subtitle: 'Roasted & spiced packs'),
    CollectionItem(handle: 'makhana', title: 'Makhana', subtitle: 'Fox nuts & light snacks'),
    CollectionItem(handle: 'honey-infusions', title: 'Honey & Honey Infusions', subtitle: 'Raw & infused jars'),
    CollectionItem(handle: 'essentials-superfoods', title: 'Essentials & Superfoods', subtitle: 'Daily wellness picks'),
    CollectionItem(handle: 'gifting-combos', title: 'Gifting & Combos', subtitle: 'Festive & curated hampers'),
    CollectionItem(handle: 'dates', title: 'Dates', subtitle: 'Soft & chocolate-filled dates'),
    CollectionItem(handle: 'beverages', title: 'Beverages', subtitle: 'Nut milks & wellness mixes'),
  ];

  static const List<ProductItem> products = [
    ProductItem(
      id: 'p-dates',
      handle: 'dubai-chocolate-dates',
      title: 'Dubai Chocolate Dates - Assorted',
      collectionHandle: 'chocolates-delights',
      category: 'Chocolates',
      description: 'Assorted chocolate-coated dates crafted for gifting and indulgence.',
      nutritionSummary: 'No preservatives · Rich cacao & dates',
      rating: 4.9,
      reviewCount: 164,
      badge: 'Bestseller',
      mediaUrls: ['shopify://img/dubai-dates-1'],
      variants: [
        ProductVariant(id: 'v-dd-250', label: '250g', price: 250),
        ProductVariant(id: 'v-dd-500', label: '500g', price: 480),
      ],
    ),
    ProductItem(
      id: 'p-truffle',
      handle: 'russian-truffle-mix',
      title: 'Russian Truffle Mix 250gm',
      collectionHandle: 'chocolates-delights',
      category: 'Chocolates',
      description: 'Assorted truffle chocolates packed for festive sharing.',
      nutritionSummary: '250g pack · Assorted flavours',
      rating: 4.8,
      reviewCount: 112,
      badge: 'Popular',
      mediaUrls: ['shopify://img/truffle-1'],
      variants: [
        ProductVariant(id: 'v-rt-250', label: '250g', price: 400),
      ],
    ),
    ProductItem(
      id: 'p-chew',
      handle: 'thai-chew-candy',
      title: 'Thai Chew Candy - Assorted',
      collectionHandle: 'chocolates-delights',
      category: 'Chocolates',
      description: 'Fruity chewy candies in assorted packs.',
      nutritionSummary: 'Assorted fruit notes',
      rating: 4.6,
      reviewCount: 74,
      badge: 'New',
      mediaUrls: ['shopify://img/chew-1'],
      variants: [
        ProductVariant(id: 'v-tc-250', label: '250g', price: 175),
      ],
    ),
    ProductItem(
      id: 'p-cashew',
      handle: 'poshtikam-cashew-small',
      title: 'Poshtikam Cashew Small',
      collectionHandle: 'premium-nuts',
      category: 'Nuts',
      description: 'Crisp, naturally sweet cashew pieces for daily snacking.',
      nutritionSummary: 'Per 30g: 165 kcal · Magnesium & Zinc',
      rating: 4.8,
      reviewCount: 198,
      badge: 'Bestseller',
      mediaUrls: ['shopify://img/cashew-1'],
      variants: [
        ProductVariant(id: 'v-cs-250', label: '250g', price: 300),
        ProductVariant(id: 'v-cs-500', label: '500g', price: 580),
      ],
    ),
    ProductItem(
      id: 'p-anjeer',
      handle: 'poshtikam-premium-anjeer',
      title: 'Poshtikam Premium Anjeer',
      collectionHandle: 'dry-fruits',
      category: 'Dry Fruits',
      description: 'Whole dried figs selected for natural sweetness and fiber.',
      nutritionSummary: 'High dietary fiber · Iron rich',
      rating: 4.9,
      reviewCount: 141,
      badge: 'Top Rated',
      mediaUrls: ['shopify://img/anjeer-1'],
      variants: [
        ProductVariant(id: 'v-aj-250', label: '250g', price: 375),
      ],
    ),
    ProductItem(
      id: 'p-pumpkin',
      handle: 'poshtikam-pumpkin-seeds',
      title: 'Poshtikam Pumpkin Seeds',
      collectionHandle: 'seeds-super-seeds',
      category: 'Seeds',
      description: 'Clean roasted pumpkin seeds for salads, bowls, and snacking.',
      nutritionSummary: 'Plant protein · Omega-6',
      rating: 4.7,
      reviewCount: 89,
      badge: 'Superfood',
      mediaUrls: ['shopify://img/pumpkin-1'],
      variants: [
        ProductVariant(id: 'v-pk-250', label: '250g', price: 200),
      ],
    ),
    ProductItem(
      id: 'p-corn',
      handle: 'poshtikam-roasted-corn-250gm',
      title: 'Poshtikam Roasted Corn 250gm',
      collectionHandle: 'flavoured-masala-dry-fruits',
      category: 'Snacks',
      description: 'Crunchy roasted corn kernels.',
      nutritionSummary: '250g pack · Currently sold out',
      rating: 4.5,
      reviewCount: 42,
      badge: 'Sold Out',
      inStock: false,
      mediaUrls: ['shopify://img/corn-1'],
      variants: [
        ProductVariant(id: 'v-cn-250', label: '250g', price: 300, available: false),
      ],
    ),
  ];
}
