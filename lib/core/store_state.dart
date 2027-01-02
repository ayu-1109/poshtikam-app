import 'package:flutter/material.dart';
import 'shopify_client.dart';

class CartLine {
  final StorefrontProduct product;
  int quantity;

  CartLine({required this.product, this.quantity = 1});
}

class StoreState extends ChangeNotifier {
  StoreState._();
  static final StoreState instance = StoreState._();

  final Map<String, StorefrontProduct> _wishlist = {};
  final Map<String, CartLine> _cart = {};

  List<StorefrontProduct> get wishlistItems => _wishlist.values.toList();
  List<CartLine> get cartItems => _cart.values.toList();

  int get wishlistCount => _wishlist.length;
  int get cartCount =>
      _cart.values.fold<int>(0, (sum, line) => sum + line.quantity);

  bool isWishlisted(String productId) => _wishlist.containsKey(productId);

  void toggleWishlist(StorefrontProduct product) {
    if (_wishlist.containsKey(product.id)) {
      _wishlist.remove(product.id);
    } else {
      _wishlist[product.id] = product;
    }
    notifyListeners();
  }

  void addToCart(StorefrontProduct product) {
    final existing = _cart[product.id];
    if (existing != null) {
      existing.quantity += 1;
    } else {
      _cart[product.id] = CartLine(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void updateQuantity(String productId, int delta) {
    final existing = _cart[productId];
    if (existing == null) return;
    final next = existing.quantity + delta;
    if (next <= 0) {
      _cart.remove(productId);
    } else {
      existing.quantity = next;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}

void showStoreBagSheet(BuildContext context, {int initialTab = 0}) {
  const royalPlum = Color(0xFF531954);
  const warmGold = Color(0xFFC49A45);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFFAF7FA),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DefaultTabController(
        length: 2,
        initialIndex: initialTab,
        child: AnimatedBuilder(
          animation: StoreState.instance,
          builder: (context, _) {
            final state = StoreState.instance;
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.72,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  TabBar(
                    labelColor: royalPlum,
                    unselectedLabelColor: Colors.black54,
                    indicatorColor: warmGold,
                    tabs: [
                      Tab(text: 'Cart (${state.cartCount})'),
                      Tab(text: 'Wishlist (${state.wishlistCount})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        state.cartItems.isEmpty
                            ? const Center(child: Text('Your cart is empty.'))
                            : ListView.separated(
                                padding: const EdgeInsets.all(14),
                                itemCount: state.cartItems.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final line = state.cartItems[i];
                                  final p = line.product;
                                  return Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: warmGold.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: SizedBox(
                                            width: 58,
                                            height: 58,
                                            child: p.imageUrl != null
                                                ? Image.network(
                                                    p.imageUrl!,
                                                    fit: BoxFit.cover,
                                                  )
                                                : const ColoredBox(
                                                    color: Color(0xFFF0EAF0),
                                                    child: Icon(Icons.inventory_2),
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              if (p.priceAmount != null)
                                                Text(
                                                  '${p.currencyCode ?? ''} ${p.priceAmount}',
                                                  style: const TextStyle(
                                                    color: royalPlum,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.remove_circle_outline,
                                              ),
                                              onPressed: () => state
                                                  .updateQuantity(p.id, -1),
                                            ),
                                            Text('${line.quantity}'),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.add_circle_outline,
                                              ),
                                              onPressed: () => state
                                                  .updateQuantity(p.id, 1),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                        state.wishlistItems.isEmpty
                            ? const Center(
                                child: Text('No saved items in wishlist.'),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(14),
                                itemCount: state.wishlistItems.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final p = state.wishlistItems[i];
                                  return ListTile(
                                    tileColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(
                                        color: warmGold.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: p.imageUrl != null
                                            ? Image.network(
                                                p.imageUrl!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Icon(Icons.favorite),
                                      ),
                                    ),
                                    title: Text(
                                      p.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: p.priceAmount != null
                                        ? Text(
                                            '${p.currencyCode ?? ''} ${p.priceAmount}',
                                          )
                                        : null,
                                    trailing: Wrap(
                                      spacing: 4,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.add_shopping_cart,
                                            color: royalPlum,
                                          ),
                                          onPressed: () => state.addToCart(p),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: () =>
                                              state.toggleWishlist(p),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
