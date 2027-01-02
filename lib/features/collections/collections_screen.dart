import 'package:flutter/material.dart';
import 'collection_products_screen.dart';

class CollectionItem {
  final String title;
  final String handle;

  const CollectionItem(this.title, this.handle);
}

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  static const Color royalPlum = Color(0xFF531954);
  static const Color warmGold = Color(0xFFC49A45);

  static const List<CollectionItem> _collections = [
    CollectionItem('1. Premium Nuts', 'premium-nuts'),
    CollectionItem('2. Dry Fruits', 'dry-fruits'),
    CollectionItem('3. Seeds & Berries', 'seeds-berries'),
    CollectionItem('4. Breakfast & Healthy Mixes', 'breakfast-healthy-mixes'),
    CollectionItem('5. Chocolates', 'chocolates'),
    CollectionItem('6. Dates', 'dates'),
    CollectionItem('7. Roasted Snacks', 'roasted-snacks'),
    CollectionItem('8. Gift Boxes', 'gift-boxes'),
    CollectionItem('9. Trail Mixes', 'trail-mixes'),
    CollectionItem('10. Nut Butters', 'nut-butters'),
    CollectionItem('11. Traditional Sweets', 'traditional-sweets'),
    CollectionItem('12. Organic Staples', 'organic-staples'),
    CollectionItem('13. Combos & Packs', 'combos-packs'),
    CollectionItem('14. Beverages', 'beverages'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Collections'),
        backgroundColor: royalPlum,
        foregroundColor: Colors.white,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _collections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = _collections[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: warmGold.withValues(alpha: 0.45)),
            ),
            child: ListTile(
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('handle: ${item.handle}'),
              trailing: const Icon(Icons.chevron_right, color: royalPlum),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CollectionProductsScreen(
                      title: item.title,
                      handle: item.handle,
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
