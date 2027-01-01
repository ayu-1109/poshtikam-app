import 'package:flutter/foundation.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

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

  static ValueNotifier<GraphQLClient> createClient() {
    final HttpLink httpLink = HttpLink(
      'https://$storeDomain/api/$apiVersion/graphql.json',
      defaultHeaders: {
        'X-Shopify-Storefront-Access-Token': storefrontToken,
        'Content-Type': 'application/json',
      },
    );

    return ValueNotifier(
      GraphQLClient(
        link: httpLink,
        cache: GraphQLCache(store: InMemoryStore()),
      ),
    );
  }
}
