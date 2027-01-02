import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'core/store_state.dart';
import 'features/collections/collections_screen.dart';
import 'features/home/home_screen.dart';
import 'features/search/search_screen.dart';

void main() {
  runApp(const PoshtikamApp());
}

class PoshtikamApp extends StatelessWidget {
  const PoshtikamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poshtikam',
      debugShowCheckedModeBanner: false,
      theme: PoshtikamTheme.themeData,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenCollections: () => setState(() => _index = 1),
        onOpenSearch: () => setState(() => _index = 2),
      ),
      CollectionsScreen(onOpenSearch: () => setState(() => _index = 2)),
      const SearchScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: PoshtikamTheme.backgroundWhite,
        indicatorColor: PoshtikamTheme.accentPurple.withValues(alpha: 0.12),
        onDestinationSelected: (i) {
          if (i == 3) {
            showStoreBagSheet(context, initialTab: 0);
            return;
          }
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: PoshtikamTheme.accentPurple),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(
              Icons.grid_view,
              color: PoshtikamTheme.accentPurple,
            ),
            label: 'Collections',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search, color: PoshtikamTheme.accentPurple),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_basket_outlined),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}
