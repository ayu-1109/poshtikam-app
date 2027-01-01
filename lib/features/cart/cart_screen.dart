import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  static const double freeShippingThreshold = 1999.0;
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final progress = (state.subtotal / freeShippingThreshold).clamp(0.0, 1.0);
    final remaining = (freeShippingThreshold - state.subtotal).clamp(0.0, freeShippingThreshold);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  remaining == 0
                      ? 'Unlocked: Free Shipping (₹1,999/-+)'
                      : 'Add ₹${remaining.toInt()} more for Free Shipping',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: PoshtikamColors.royalPlum),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  color: PoshtikamColors.royalPlum,
                  backgroundColor: PoshtikamColors.warmGoldLight,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (state.cart.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Your cart is empty.', textAlign: TextAlign.center),
            ),
          )
        else
          ...state.cart.map(
            (line) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${line.product.title} (${line.variant.label})'),
                subtitle: Text('Rs. ${line.lineTotal.toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => ref
                          .read(appStateProvider.notifier)
                          .updateQuantity(line.product.id, line.variant.id, -1),
                    ),
                    Text('${line.quantity}'),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => ref
                          .read(appStateProvider.notifier)
                          .updateQuantity(line.product.id, line.variant.id, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  hintText: 'Discount code (FIRST150)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () => ref.read(appStateProvider.notifier).applyDiscountCode(_codeController.text),
              child: const Text('Apply'),
            ),
          ],
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.card_giftcard, color: PoshtikamColors.royalPlum),
          title: Text(state.giftWrap ? 'Gift wrap enabled' : 'Add gift wrap or note'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/gifting'),
        ),
        const Divider(),
        Text('Subtotal: Rs. ${state.subtotal.toStringAsFixed(2)}'),
        if (state.discountAmount > 0) Text('First-order discount: -Rs. 150.00'),
        Text(
          'Estimated Total: Rs. ${state.payableEstimate.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: PoshtikamColors.royalPlum),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: state.cart.isEmpty
              ? null
              : () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Checkout Kit handoff ready (tag: source=mobile_app)')),
                  ),
          child: const Text('Proceed to Checkout Kit'),
        ),
      ],
    );
  }
}
