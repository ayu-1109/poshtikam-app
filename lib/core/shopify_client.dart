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

  StorefrontCollection copyWith({String? imageUrl}) => StorefrontCollection(
        id: id,
        title: title,
        handle: handle,
        description: description,
        imageUrl: imageUrl ?? this.imageUrl,
      );
}

class ProductVariantOption {
  final String id;
  final String title;
  final String priceAmount;
  final String? compareAtAmount;
  final String? currencyCode;
  final bool availableForSale;

  const ProductVariantOption({
    required this.id,
    required this.title,
    required this.priceAmount,
    this.compareAtAmount,
    this.currencyCode,
    required this.availableForSale,
  });
}

class StorefrontProduct {
  final String id;
  final String title;
  final String handle;
  final String description;
  final List<String> images;
  final List<ProductVariantOption> variants;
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
    this.description = '',
    this.images = const [],
    this.variants = const [],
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
      final imgEdges = (node['images'] as Map<String, dynamic>?)?['edges']
              as List<dynamic>? ??
          const [];
      final gallery = imgEdges
          .map((e) => ((e as Map<String, dynamic>)['node']
              as Map<String, dynamic>?)?['url'] as String?)
          .whereType<String>()
          .where((u) => u.isNotEmpty)
          .toList();

      final priceRange = node['priceRange'] as Map<String, dynamic>?;
      final minPrice = priceRange?['minVariantPrice'] as Map<String, dynamic>?;
      final compareRange =
          node['compareAtPriceRange'] as Map<String, dynamic>?;
      final minCompare =
          compareRange?['minVariantPrice'] as Map<String, dynamic>?;

      final vEdges = (node['variants'] as Map<String, dynamic>?)?['edges']
              as List<dynamic>? ??
          const [];
      final variants = vEdges.map((ve) {
        final vn =
            (ve as Map<String, dynamic>)['node'] as Map<String, dynamic>;
        final p = vn['price'] as Map<String, dynamic>?;
        final c = vn['compareAtPrice'] as Map<String, dynamic>?;
        final pAmt = p?['amount']?.toString() ??
            minPrice?['amount']?.toString() ??
            '0';
        final cAmt = c?['amount']?.toString();
        final pVal = double.tryParse(pAmt) ?? 0;
        final cVal = double.tryParse(cAmt ?? '') ?? 0;
        return ProductVariantOption(
          id: vn['id'] as String? ?? '',
          title: vn['title'] as String? ?? 'Default',
          priceAmount: pAmt,
          compareAtAmount: (cVal > pVal && cVal > 0) ? cAmt : null,
          currencyCode: p?['currencyCode']?.toString(),
          availableForSale: vn['availableForSale'] as bool? ?? true,
        );
      }).toList();

      final firstVariant = variants.isNotEmpty ? variants.first : null;
      final compareAmount =
          firstVariant?.compareAtAmount ?? minCompare?['amount']?.toString();
      final priceAmount =
          firstVariant?.priceAmount ?? minPrice?['amount']?.toString();
      final parsedPrice = double.tryParse(priceAmount ?? '') ?? 0;
      final parsedCompare = double.tryParse(compareAmount ?? '') ?? 0;
      final primaryImg = featured?['url'] as String? ??
          (gallery.isNotEmpty ? gallery.first : null);

      return StorefrontProduct(
        id: node['id'] as String? ?? '',
        title: node['title'] as String? ?? '',
        handle: node['handle'] as String? ?? '',
        description: (node['description'] as String? ?? '').trim(),
        images: primaryImg != null && !gallery.contains(primaryImg)
            ? [primaryImg, ...gallery]
            : gallery,
        variants: variants,
        variantId: firstVariant?.id,
        imageUrl: primaryImg,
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
              products(first: 1) {
                edges {
                  node {
                    featuredImage { url }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final rawData = await _postGraphQL(query, {'first': first});
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final edges = (data['collections'] as Map<String, dynamic>?)?['edges']
            as List<dynamic>? ??
        const [];

    return edges.map((edge) {
      final node =
          (edge as Map<String, dynamic>)['node'] as Map<String, dynamic>;
      final colImg =
          (node['image'] as Map<String, dynamic>?)?['url'] as String?;
      final prodEdges = (node['products'] as Map<String, dynamic>?)?['edges']
              as List<dynamic>? ??
          const [];
      String? fallbackImg;
      if (prodEdges.isNotEmpty) {
        final pNode = (prodEdges.first as Map<String, dynamic>)['node']
            as Map<String, dynamic>?;
        fallbackImg = (pNode?['featuredImage'] as Map<String, dynamic>?)?['url']
            as String?;
      }
      final resolvedUrl =
          (colImg != null && colImg.isNotEmpty) ? colImg : fallbackImg;

      return StorefrontCollection(
        id: node['id'] as String? ?? '',
        title: node['title'] as String? ?? '',
        handle: node['handle'] as String? ?? '',
        description: node['description'] as String?,
        imageUrl: resolvedUrl,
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
                description
                availableForSale
                featuredImage { url }
                images(first: 6) {
                  edges { node { url } }
                }
                priceRange {
                  minVariantPrice { amount currencyCode }
                }
                compareAtPriceRange {
                  minVariantPrice { amount currencyCode }
                }
                variants(first: 10) {
                  edges {
                    node {
                      id
                      title
                      availableForSale
                      price { amount currencyCode }
                      compareAtPrice { amount currencyCode }
                    }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final rawData =
        await _postGraphQL(query, {'handle': handle, 'first': first});
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final collection = data['collection'] as Map<String, dynamic>?;
    if (collection == null) {
      throw Exception('Collection not found for handle: $handle');
    }
    return _parseProductEdges(
      (collection['products'] as Map<String, dynamic>?)?['edges']
          as List<dynamic>?,
    );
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
              description
              availableForSale
              featuredImage { url }
              images(first: 4) {
                edges { node { url } }
              }
              priceRange {
                minVariantPrice { amount currencyCode }
              }
              compareAtPriceRange {
                minVariantPrice { amount currencyCode }
              }
              variants(first: 10) {
                edges {
                  node {
                    id
                    title
                    availableForSale
                    price { amount currencyCode }
                    compareAtPrice { amount currencyCode }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final rawData =
        await _postGraphQL(query, {'query': trimmed, 'first': first});
    final data =
        (rawData as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    return _parseProductEdges(
      (data['products'] as Map<String, dynamic>?)?['edges'] as List<dynamic>?,
    );
  }
}
