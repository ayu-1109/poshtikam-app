import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/shopify_client.dart';
import '../../widgets/poshtikam_header.dart';
import '../../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ShopifyClient _client = ShopifyClient();
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  String? _error;
  List<StorefrontProduct> _results = const [];

  static const List<String> _chips = [
    'Gud Chana',
    'Almonds',
    'Cashew',
    'Anjeer',
  ];

  String _normalize(String input) {
    final low = input.trim().toLowerCase();
    if (low == 'guruchana' || low == 'guru chana' || low == 'gudchana') {
      return 'Gud Chana';
    }
    return input.trim();
  }

  Future<void> _search(String raw) async {
    final q = _normalize(raw);
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var items = await _client.searchProducts(q);
      if (items.isEmpty && !q.endsWith('*')) {
        items = await _client.searchProducts('title:$q*');
      }
      if (!mounted) return;
      setState(() {
        _results = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PoshtikamHeader(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search Gud Chana, Almonds, Anjeer...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: PoshtikamTheme.accentPurple,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: PoshtikamTheme.accentPurple),
                  onPressed: () => _search(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                  borderSide: const BorderSide(color: PoshtikamTheme.borderGrey),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(_chips[i]),
                onPressed: () {
                  _controller.text = _chips[i];
                  _search(_chips[i]);
                },
              ),
            ),
          ),
          if (_loading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: PoshtikamTheme.accentPurple),
              ),
            )
          else if (_error != null)
            Expanded(child: Center(child: Text('Search error: $_error')))
          else
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.66,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _results.length,
                itemBuilder: (_, i) => WokieeProductCard(product: _results[i]),
              ),
            ),
        ],
      ),
    );
  }
}
