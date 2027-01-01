import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';
import '../../shared/brand_widgets.dart';
import '../home/home_screen.dart';
import '../collections/collections_screen.dart';
import '../search/search_screen.dart';
import '../cart/cart_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const AppShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(appStateProvider).cart.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

    final tabs = [
      HomeScreen(onOpenCollections: () => setState(() => _index = 1)),
      const CollectionsScreen(),
      const SearchScreen(),
      const CartScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const PoshtikamLogo(fontSize: 20),
        actions: [
          IconButton(
            icon: const Icon(Icons.card_giftcard),
            onPressed: () => context.push('/gifting'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/account'),
          ),
        ],
      ),
      body: tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: PoshtikamColors.warmGoldLight,
        onDestinationSelected: (idx) => setState(() => _index = idx),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.grid_view), label: 'Collections'),
          const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: PoshtikamColors.royalPlum,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}
