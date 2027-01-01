import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';
import '../../shared/mock_catalog.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final wishlisted = MockCatalog.products.where((p) => state.wishlistIds.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Account & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(state.isLoggedIn ? state.customerName : 'Poshtikam Member'),
              subtitle: const Text('Plot No. B/74, Vyapar Vihar, Bilaspur, CG 495001'),
              trailing: FilledButton.tonal(
                onPressed: () => ref.read(appStateProvider.notifier).signIn('Poshtikam Member'),
                child: Text(state.isLoggedIn ? 'Active' : 'Sign In'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Wishlist (${wishlisted.length})', style: const TextStyle(fontWeight: FontWeight.w700)),
          ...wishlisted.map(
            (p) => Card(
              child: ListTile(
                title: Text(p.title),
                subtitle: Text('Rs. ${p.variants.first.price.toStringAsFixed(2)}'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.support_agent, color: PoshtikamColors.royalPlum),
            label: const Text('WhatsApp Support (+91-7023092309)'),
            onPressed: () async {
              final uri = Uri.parse('https://wa.me/917023092309?text=Hi%20Poshtikam%20support');
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
    );
  }
}
