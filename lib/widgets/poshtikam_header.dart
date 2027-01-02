import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/store_state.dart';

class PoshtikamHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;
  final bool showBack;

  const PoshtikamHeader({
    super.key,
    this.onSearchTap,
    this.onWishlistTap,
    this.onCartTap,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2B0B30),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              else
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: onSearchTap,
                ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Image.network(
                      PoshtikamTheme.bannerLogoUrl,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Image.network(
                        PoshtikamTheme.headerLogoUrl,
                        height: 44,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Text(
                          'POSHTIKAM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: StoreState.instance,
                builder: (context, _) {
                  final state = StoreState.instance;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          state.wishlistCount > 0
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.white,
                        ),
                        onPressed: onWishlistTap ??
                            () => showStoreBagSheet(context, initialTab: 1),
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.shopping_basket_outlined,
                              color: Colors.white,
                            ),
                            onPressed: onCartTap ??
                                () => showStoreBagSheet(context, initialTab: 0),
                          ),
                          if (state.cartCount > 0)
                            Positioned(
                              right: 5,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: PoshtikamTheme.accentPurple,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${state.cartCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
