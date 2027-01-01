import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'mock_catalog.dart';

class CartLine {
  final ProductItem product;
  final ProductVariant variant;
  final int quantity;

  const CartLine({
    required this.product,
    required this.variant,
    required this.quantity,
  });

  double get lineTotal => variant.price * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
        product: product,
        variant: variant,
        quantity: quantity ?? this.quantity,
      );
}

class AddressEntry {
  final String label;
  final String line1;
  final String cityPincode;
  final bool isDefault;

  const AddressEntry({
    required this.label,
    required this.line1,
    required this.cityPincode,
    this.isDefault = false,
  });
}

class AppState {
  final bool onboardingComplete;
  final bool isLoggedIn;
  final String customerName;
  final List<CartLine> cart;
  final Set<String> wishlistIds;
  final String discountCode;
  final bool firstOrderOfferClaimed;
  final bool giftWrap;
  final String giftMessage;
  final List<AddressEntry> addresses;

  const AppState({
    this.onboardingComplete = false,
    this.isLoggedIn = false,
    this.customerName = 'Guest Shopper',
    this.cart = const [],
    this.wishlistIds = const {'p-dates'},
    this.discountCode = '',
    this.firstOrderOfferClaimed = false,
    this.giftWrap = false,
    this.giftMessage = '',
    this.addresses = const [
      AddressEntry(
        label: 'Home',
        line1: 'Plot No. B/74, Vyapar Vihar, Zone-1',
        cityPincode: 'Bilaspur, Chhattisgarh 495001',
        isDefault: true,
      ),
    ],
  });

  double get subtotal => cart.fold(0, (sum, item) => sum + item.lineTotal);
  double get discountAmount => firstOrderOfferClaimed ? 150.0 : 0.0;
  double get payableEstimate => (subtotal - discountAmount).clamp(0, double.infinity);

  AppState copyWith({
    bool? onboardingComplete,
    bool? isLoggedIn,
    String? customerName,
    List<CartLine>? cart,
    Set<String>? wishlistIds,
    String? discountCode,
    bool? firstOrderOfferClaimed,
    bool? giftWrap,
    String? giftMessage,
    List<AddressEntry>? addresses,
  }) {
    return AppState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      customerName: customerName ?? this.customerName,
      cart: cart ?? this.cart,
      wishlistIds: wishlistIds ?? this.wishlistIds,
      discountCode: discountCode ?? this.discountCode,
      firstOrderOfferClaimed: firstOrderOfferClaimed ?? this.firstOrderOfferClaimed,
      giftWrap: giftWrap ?? this.giftWrap,
      giftMessage: giftMessage ?? this.giftMessage,
      addresses: addresses ?? this.addresses,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(const AppState());

  void completeOnboarding() => state = state.copyWith(onboardingComplete: true);

  void toggleWishlist(String productId) {
    final next = Set<String>.from(state.wishlistIds);
    if (!next.add(productId)) next.remove(productId);
    state = state.copyWith(wishlistIds: next);
  }

  void addToCart(ProductItem product, ProductVariant variant) {
    final next = List<CartLine>.from(state.cart);
    final idx = next.indexWhere(
      (line) => line.product.id == product.id && line.variant.id == variant.id,
    );
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(quantity: next[idx].quantity + 1);
    } else {
      next.add(CartLine(product: product, variant: variant, quantity: 1));
    }
    state = state.copyWith(cart: next);
  }

  void updateQuantity(String productId, String variantId, int delta) {
    final next = <CartLine>[];
    for (final line in state.cart) {
      if (line.product.id == productId && line.variant.id == variantId) {
        final updatedQty = line.quantity + delta;
        if (updatedQty > 0) next.add(line.copyWith(quantity: updatedQty));
      } else {
        next.add(line);
      }
    }
    state = state.copyWith(cart: next);
  }

  void applyDiscountCode(String code) {
    final normalized = code.trim().toUpperCase();
    state = state.copyWith(
      discountCode: normalized,
      firstOrderOfferClaimed: normalized == 'FIRST150' ? true : state.firstOrderOfferClaimed,
    );
  }

  void claimFirstOrderOffer() =>
      state = state.copyWith(firstOrderOfferClaimed: true, discountCode: 'FIRST150');

  void setGifting({required bool giftWrap, required String giftMessage}) =>
      state = state.copyWith(giftWrap: giftWrap, giftMessage: giftMessage);

  void signIn(String name) =>
      state = state.copyWith(isLoggedIn: true, customerName: name);
}

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>(
  (ref) => AppStateNotifier(),
);
