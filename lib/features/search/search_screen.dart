import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/mock_catalog.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _sortBy = 'featured';
  bool _inStockOnly = false;
  bool _gridMode = true;

  @override
  Widget build(BuildContext context) {
    var list = MockCatalog.products.where((p) {
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      final matchesStock = !_inStockOnly || p.inStock;
      return matchesQuery && matchesStock;
    }).toList();

    if (_sortBy == 'price_asc') {
      list.sort((a, b) => a.variants.first.price.compareTo(b.variants.first.price));
    } else if (_sortBy == 'price_desc') {
      list.sort((a, b) => b.variants.first.price.compareTo(a.variants.first.price));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search dates, cashews, anjeer, truffles...',
            filled: true,
            fillColor: PoshtikamColors.cardSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            DropdownButton<String>(
              value: _sortBy,
              items: const [
                DropdownMenuItem(value: 'featured', child: Text('Sort: Featured')),
                DropdownMenuItem(value: 'price_asc', child: Text('Price: Low → High')),
                DropdownMenuItem(value: 'price_desc', child: Text('Price: High → Low')),
              ],
              onChanged: (v) => setState(() => _sortBy = v ?? 'featured'),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('In stock'),
              selected: _inStockOnly,
              onSelected: (v) => setState(() => _inStockOnly = v),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(_gridMode ? Icons.view_list : Icons.grid_view),
              onPressed: () => setState(() => _gridMode = !_gridMode),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_gridMode)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final p = list[i];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push('/product/${p.handle}'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.inStock ? p.badge.toUpperCase() : 'SOLD OUT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: p.inStock ? PoshtikamColors.warmGold : Colors.red,
                          ),
                        ),
                        const Spacer(),
                        Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 2),
                        const SizedBox(height: 6),
                        Text(
                          'Rs. ${p.variants.first.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: PoshtikamColors.royalPlum,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          )
        else
          ...list.map(
            (p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(p.title),
                subtitle: Text(p.inStock ? p.category : 'Sold Out'),
                trailing: Text(
                  'Rs. ${p.variants.first.price.toStringAsFixed(2)}',
                  style: const TextStyle(color: PoshtikamColors.royalPlum, fontWeight: FontWeight.w700),
                ),
                onTap: () => context.push('/product/${p.handle}'),
              ),
            ),
          ),
      ],
    );
  }
}
