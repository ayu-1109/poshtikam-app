import 'package:flutter/material.dart';
import 'app_theme.dart';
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
  String orderNote = '';
  String appliedDiscountCode = '';

  List<StorefrontProduct> get wishlistItems => _wishlist.values.toList();
  List<CartLine> get cartItems => _cart.values.toList();

  int get wishlistCount => _wishlist.length;
  int get cartCount =>
      _cart.values.fold<int>(0, (sum, line) => sum + line.quantity);

  int quantityInCart(String productId) => _cart[productId]?.quantity ?? 0;

  double get subtotal {
    double total = 0;
    for (final line in _cart.values) {
      final price = double.tryParse(line.product.priceAmount ?? '0') ?? 0;
      total += price * line.quantity;
    }
    return total;
  }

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

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void setOrderNote(String note) {
    orderNote = note;
    notifyListeners();
  }

  void applyDiscountCode(String code) {
    appliedDiscountCode = code.trim().toUpperCase();
    notifyListeners();
  }
}

void showStoreBagSheet(BuildContext context, {int initialTab = 0}) {
  final noteController =
      TextEditingController(text: StoreState.instance.orderNote);
  final codeController =
      TextEditingController(text: StoreState.instance.appliedDiscountCode);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: PoshtikamTheme.backgroundWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return DefaultTabController(
        length: 2,
        initialIndex: initialTab,
        child: AnimatedBuilder(
          animation: StoreState.instance,
          builder: (context, _) {
            final state = StoreState.instance;
            final subtotal = state.subtotal;
            final threshold = PoshtikamTheme.freeShippingThreshold;
            final remaining = (threshold - subtotal).clamp(0, threshold);
            final progress = (subtotal / threshold).clamp(0.0, 1.0);
            final deliveryFee =
                subtotal == 0 || subtotal >= threshold ? 0.0 : 80.0;
            final discount =
                state.appliedDiscountCode == 'POSHTI150' && subtotal >= 500
                    ? 150.0
                    : 0.0;
            final total =
                (subtotal + deliveryFee - discount).clamp(0, double.infinity);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.84,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 6),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const Text(
                                  'Your Cart',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '${state.cartCount} Items',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.shopping_basket_outlined,
                            color: PoshtikamTheme.accentPurple,
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      labelColor: PoshtikamTheme.accentPurple,
                      unselectedLabelColor: Colors.black54,
                      indicatorColor: PoshtikamTheme.accentPurple,
                      tabs: [
                        Tab(text: 'Cart (${state.cartCount})'),
                        Tab(text: 'Wishlist (${state.wishlistCount})'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          state.cartItems.isEmpty
                              ? _EmptyCartView(onClose: () => Navigator.of(ctx).pop())
                              : Column(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      color: PoshtikamTheme.surfaceGrey,
                                      child: Column(
                                        children: [
                                          Text(
                                            remaining == 0 && subtotal > 0
                                                ? 'You unlocked FREE shipping!'
                                                : 'You are Rs. ${remaining.toStringAsFixed(0)} away from FREE shipping!',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: LinearProgressIndicator(
                                              value: progress,
                                              minHeight: 7,
                                              backgroundColor:
                                                  PoshtikamTheme.dividerGrey,
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                      Color>(
                                                PoshtikamTheme.actionGreen,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Free shipping on orders above Rs. 1,999',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: ListView.separated(
                                        padding: const EdgeInsets.all(12),
                                        itemCount: state.cartItems.length,
                                        separatorBuilder: (_, __) =>
                                            const Divider(height: 16),
                                        itemBuilder: (_, i) {
                                          final line = state.cartItems[i];
                                          final p = line.product;
                                          return Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(
                                                  PoshtikamTheme.radius,
                                                ),
                                                child: SizedBox(
                                                  width: 64,
                                                  height: 64,
                                                  child: p.imageUrl != null
                                                      ? Image.network(
                                                          p.imageUrl!,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : const ColoredBox(
                                                          color: PoshtikamTheme
                                                              .surfaceGrey,
                                                          child: Icon(
                                                            Icons.inventory_2,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      p.title,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      'Rs. ${p.priceAmount ?? '0'}',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Row(
                                                      children: [
                                                        _StepperBtn(
                                                          icon: Icons.remove,
                                                          onTap: () => state
                                                              .updateQuantity(
                                                            p.id,
                                                            -1,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                horizontal: 12,
                                                              ),
                                                          child: Text(
                                                            '${line.quantity}',
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                        _StepperBtn(
                                                          icon: Icons.add,
                                                          onTap: () => state
                                                              .updateQuantity(
                                                            p.id,
                                                            1,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  size: 20,
                                                ),
                                                onPressed: () =>
                                                    state.removeFromCart(p.id),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        6,
                                        14,
                                        14,
                                      ),
                                      child: Column(
                                        children: [
                                          TextField(
                                            controller: noteController,
                                            onChanged: state.setOrderNote,
                                            decoration: InputDecoration(
                                              hintText: 'Add order note...',
                                              isDense: true,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  PoshtikamTheme.radius,
                                                ),
                                                borderSide: const BorderSide(
                                                  color:
                                                      PoshtikamTheme.borderGrey,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller: codeController,
                                                  decoration: InputDecoration(
                                                    hintText:
                                                        'Discount code (POSHTI150)',
                                                    isDense: true,
                                                    contentPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        PoshtikamTheme.radius,
                                                      ),
                                                      borderSide:
                                                          const BorderSide(
                                                        color: PoshtikamTheme
                                                            .borderGrey,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      PoshtikamTheme.accentPurple,
                                                  side: const BorderSide(
                                                    color: PoshtikamTheme
                                                        .accentPurple,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      PoshtikamTheme.radius,
                                                    ),
                                                  ),
                                                ),
                                                onPressed: () =>
                                                    state.applyDiscountCode(
                                                  codeController.text,
                                                ),
                                                child: const Text('Apply'),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          _SummaryRow(
                                            label: 'Subtotal',
                                            value:
                                                'Rs. ${subtotal.toStringAsFixed(0)}',
                                          ),
                                          _SummaryRow(
                                            label: 'Delivery',
                                            value: deliveryFee == 0
                                                ? 'FREE'
                                                : 'Rs. ${deliveryFee.toStringAsFixed(0)}',
                                          ),
                                          if (discount > 0)
                                            _SummaryRow(
                                              label:
                                                  'Discount (${state.appliedDiscountCode})',
                                              value:
                                                  '-Rs. ${discount.toStringAsFixed(0)}',
                                            ),
                                          const Divider(height: 14),
                                          _SummaryRow(
                                            label: 'Total',
                                            value:
                                                'Rs. ${total.toStringAsFixed(0)}',
                                            bold: true,
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            width: double.infinity,
                                            height: 46,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Proceeding to Shopify checkout...',
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: const Text('Check Out  →'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                          state.wishlistItems.isEmpty
                              ? const Center(
                                  child: Text('No saved items in wishlist.'),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(12),
                                  itemCount: state.wishlistItems.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 12),
                                  itemBuilder: (_, i) {
                                    final p = state.wishlistItems[i];
                                    return ListTile(
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          PoshtikamTheme.radius,
                                        ),
                                        child: SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: p.imageUrl != null
                                              ? Image.network(
                                                  p.imageUrl!,
                                                  fit: BoxFit.cover,
                                                )
                                              : const ColoredBox(
                                                  color:
                                                      PoshtikamTheme.surfaceGrey,
                                                  child: Icon(Icons.favorite),
                                                ),
                                        ),
                                      ),
                                      title: Text(
                                        p.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(
                                        'Rs. ${p.priceAmount ?? '0'}',
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_shopping_cart,
                                              color: PoshtikamTheme.actionGreen,
                                            ),
                                            onPressed: () => state.addToCart(p),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline),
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
              ),
            );
          },
        ),
      );
    },
  );
}

class _EmptyCartView extends StatelessWidget {
  final VoidCallback onClose;

  const _EmptyCartView({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: Colors.black38,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Cart is Empty',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: PoshtikamTheme.accentPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              onPressed: onClose,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Continue Shopping'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Have an account?',
              style: TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: onClose,
              child: const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Log in',
                      style: TextStyle(
                        color: PoshtikamTheme.accentPurple,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    TextSpan(
                      text: ' to check out faster.',
                      style: TextStyle(color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: PoshtikamTheme.borderGrey),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 15),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: bold ? 15 : 13,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
