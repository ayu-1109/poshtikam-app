import 'dart:convert';
import 'package:http/http.dart' as http;

class StorefrontCollection {
  final String id;
  final String title;
  final String handle;
  final String? description;
  final String? imageUrl;

  const StorefrontCollection({
    required this.id,
    required this.title,
    required this.handle,
    this.description,
    this.imageUrl,
  });
}

class StorefrontProduct {
  final String id;
  final String title;
  final String handle;
  final String? variantId;
  final String? imageUrl;
  final String? priceAmount;
  final String? compareAtAmount;
  final String? currencyCode;
  final bool availableForSale;

  const StorefrontProduct({
    required this.id,
    required this.title,
    required this.handle,
    this.variantId,
    this.imageUrl,
    this.priceAmount,
    this.compareAtAmount,
    this.currencyCode,
    required this.availableForSale,
  });
}

class ShopifyClient {
  static const String storeDomain = String.fromEnvironment(
    'SHOPIFY_STORE_DOMAIN',
    defaultValue: 'poshtikam.myshopify.com',
  );
  static const String apiVersion = String.fromEnvironment(
    'SHOPIFY_API_VERSION',
    defaultValue: '2026-10',
  );
  static const String storefrontToken = String.fromEnvironment(
    'SHOPIFY_STOREFRONT_TOKEN',
    defaultValue: '',
  );

  Uri get _endpoint => Uri.https(storeDomain, '/api/$apiVersion/graphql.json');

  Future<dynamic> _postGraphQL(
    String query,
    Map<String, dynamic> variables,
  ) async {
    if (storefrontToken.isEmpty) {
      throw Exception('SHOPIFY_STOREFRONT_TOKEN is empty at runtime.');
    }

    final res = await http.post(
      _endpoint,
      headers: {
        'Content-Type': 'application/json',
        'X-Shopify-Storefront-Access-Token': storefrontToken,
      },
      body: jsonEncode({'query': query, 'variables': variables}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Storefront HTTP ${res.statusCode}: ${res.body}');
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['errors'] != null) {
      throw Exception('GraphQL errors: ${jsonEncode(decoded['errors'])}');
    }
    return decoded['data'] ?? <String, dynamic>{};
  }

  List<StorefrontProduct> _parseProductEdges(List<dynamic>? edges) {
    if (edges == null) return const [];
    return edges.map((edge) {
      final node =
          (edge as Map<String, dynamic>)['node'] as Map<String, dynamic>;
      final featured = node['featuredImage'] as Map<String, dynamic>?;
      final priceRange = node['priceRange'] as Map<String, dynamic>?;
      final minPrice = priceRange?['minVariantPrice'] as Map<String, dynamic>?;
      final compareRange =
          node['compareAtPriceRange'] as Map<String, dynamic>?;
      final minCompare =
          compareRange?['minVariantPrice'] as Map<String, dynamic>?;

      String? firstVariantId;
      final variants = node['variants'] as Map<String, dynamic>?;
      final vEdges = variants?['edges'] as List<dynamic>?;
      if (vEdges != null && vEdges.isNotEmpty) {
        final vNode =
            (vEdges.first as Map<String, dynamic>)['node']
                as Map<String, dynamic>?;
        firstVariantId = vNode?['id'] as String?;
      }

      final compareAmount = minCompare?['amount']?.toString();
      final priceAmount = minPrice?['amount']?.toString();
      final parsedPrice = double.tryParse(priceAmount ?? '') ?? 0;
      final parsedCompare = double.tryParse(compareAmount ?? '') ?? 0;

      return StorefrontProduct(
        id: node['id'] as String? ?? '',
        title: node['title'] as String? ?? '',
        handle: node['handle'] as String? ?? '',
        variantId: firstVariantId,
        imageUrl: featured?['url'] as String?,
        priceAmount: priceAmount,
        compareAtAmount: (parsedCompare > parsedPrice && parsedCompare > 0)
            ? compareAmount
            : null,
        currencyCode: minPrice?['currencyCode']?.toString(),
        availableForSale: node['availableForSale'] as bool? ?? false,
      );
    }).toList();
  }

  Future<List<StorefrontCollection>> fetchCollections({int first = 50}) async {
    const query = r'''
      query AllCollections($first: Int!) {
        collections(first: $first) {
          edges {
            node {
              id
              title
              handle
              description
              image { url }
            }
          }
        }
      }
    ''';

    final rawData = await _postGraphQL(query, {'first': first});
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final collections = data['collections'] as Map<String, dynamic>?;
    final edges = collections?['edges'] as List<dynamic>? ?? const [];

    return edges.map((edge) {
      final node =
          (edge as Map<String, dynamic>)['node'] as Map<String, dynamic>;
      final image = node['image'] as Map<String, dynamic>?;
      return StorefrontCollection(
        id: node['id'] as String? ?? '',
        title: node['title'] as String? ?? '',
        handle: node['handle'] as String? ?? '',
        description: node['description'] as String?,
        imageUrl: image?['url'] as String?,
      );
    }).toList();
  }

  Future<List<StorefrontProduct>> fetchCollectionProducts(
    String handle, {
    int first = 40,
  }) async {
    const query = r'''
      query CollectionProducts($handle: String!, $first: Int!) {
        collection(handle: $handle) {
          products(first: $first) {
            edges {
              node {
                id
                title
                handle
                availableForSale
                featuredImage { url }
                priceRange {
                  minVariantPrice { amount currencyCode }
                }
                compareAtPriceRange {
                  minVariantPrice { amount currencyCode }
                }
                variants(first: 1) {
                  edges {
                    node { id }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final rawData = await _postGraphQL(query, {
      'handle': handle,
      'first': first,
    });
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final collection = data['collection'] as Map<String, dynamic>?;
    if (collection == null) {
      throw Exception('Collection not found for handle: $handle');
    }
    final products = collection['products'] as Map<String, dynamic>?;
    return _parseProductEdges(products?['edges'] as List<dynamic>?);
  }

  Future<List<StorefrontProduct>> searchProducts(
    String rawQuery, {
    int first = 24,
  }) async {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return const [];

    const query = r'''
      query SearchProducts($query: String!, $first: Int!) {
        products(first: $first, query: $query) {
          edges {
            node {
              id
              title
              handle
              availableForSale
              featuredImage { url }
              priceRange {
                minVariantPrice { amount currencyCode }
              }
              compareAtPriceRange {
                minVariantPrice { amount currencyCode }
              }
              variants(first: 1) {
                edges {
                  node { id }
                }
              }
            }
          }
        }
      }
    ''';

    final rawData = await _postGraphQL(query, {
      'query': trimmed,
      'first': first,
    });
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final products = data['products'] as Map<String, dynamic>?;
    return _parseProductEdges(products?['edges'] as List<dynamic>?);
  }
}
