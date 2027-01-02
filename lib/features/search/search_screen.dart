import 'package:flutter/material.dart';
import '../../core/shopify_client.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color royalPlum = Color(0xFF531954);

  final ShopifyClient _client = ShopifyClient();
  final TextEditingController _controller = TextEditingController();

  bool _loading = false;
  String? _error;
  List<StorefrontProduct> _results = const [];

  String _normalizeQuery(String input) {
    final lower = input.trim().toLowerCase();
    if (lower == 'guruchana' || lower == 'guru chana' || lower == 'gudchana') {
      return 'Gud Chana';
    }
    return input.trim();
  }

  Future<void> _runSearch(String raw) async {
    final query = _normalizeQuery(raw);
    if (query.isEmpty) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      var items = await _client.searchProducts(query);
      if (items.isEmpty && !query.endsWith('*')) {
        items = await _client.searchProducts('title:$query*');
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: royalPlum,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _runSearch,
              decoration: InputDecoration(
                hintText: 'Search products (e.g. Gud Chana, Almonds)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _runSearch(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Search error:\n$_error'),
              ),
            )
          else if (_results.isEmpty)
            const Expanded(
              child: Center(child: Text('No matching Shopify products.')),
            )
          else
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final p = _results[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: p.imageUrl != null
                              ? Image.network(
                                  p.imageUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                )
                              : const Center(
                                  child: Icon(Icons.image_not_supported),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (p.priceAmount != null)
                                Text(
                                  '${p.currencyCode ?? ''} ${p.priceAmount}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
