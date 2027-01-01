import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/app_state.dart';

class GiftingScreen extends ConsumerStatefulWidget {
  const GiftingScreen({super.key});

  @override
  ConsumerState<GiftingScreen> createState() => _GiftingScreenState();
}

class _GiftingScreenState extends ConsumerState<GiftingScreen> {
  late bool _giftWrap;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final state = ref.read(appStateProvider);
    _giftWrap = state.giftWrap;
    _controller = TextEditingController(text: state.giftMessage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gifting Options')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Gift Wrap'),
            subtitle: const Text('Shopify order attribute: gift_wrap'),
            value: _giftWrap,
            onChanged: (v) => setState(() => _giftWrap = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Gift Message',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              ref.read(appStateProvider.notifier).setGifting(
                    giftWrap: _giftWrap,
                    giftMessage: _controller.text,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved gift_wrap & gift_message')),
              );
            },
            child: const Text('Save Gift Options'),
          ),
        ],
      ),
    );
  }
}
