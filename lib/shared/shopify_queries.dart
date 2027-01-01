class ShopifyQueries {
  static const String getCollections = r'''
    query GetCollections($first: Int = 20) {
      collections(first: $first) {
        nodes {
          id
          title
          handle
          image {
            url
            altText
          }
        }
      }
    }
  ''';

  static const String getProductsByCollection = r'''
    query GetProductsByCollection($handle: String!, $first: Int = 20) {
      collection(handle: $handle) {
        title
        products(first: $first) {
          nodes {
            id
            title
            handle
            description
            featuredImage {
              url
              altText
            }
            variants(first: 10) {
              nodes {
                id
                title
                availableForSale
                price {
                  amount
                  currencyCode
                }
              }
            }
          }
        }
      }
    }
  ''';

  static const String cartCreate = r'''
    mutation CartCreate($input: CartInput!) {
      cartCreate(input: $input) {
        cart {
          id
          checkoutUrl
          totalQuantity
          cost {
            subtotalAmount {
              amount
              currencyCode
            }
          }
        }
        userErrors {
          field
          message
        }
      }
    }
  ''';
}
