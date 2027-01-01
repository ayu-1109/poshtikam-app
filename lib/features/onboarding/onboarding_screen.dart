import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/app_state.dart';
import '../../shared/brand_widgets.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const PoshtikamLogo(fontSize: 30),
              const SizedBox(height: 6),
              const Text(
                'THE SUPER-FOOD STORE',
                style: TextStyle(
                  color: PoshtikamColors.warmGold,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Premium dates, nuts, dry fruits, chocolates, and superfoods sourced for everyday wellness.',
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PoshtikamColors.warmGoldLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PoshtikamColors.warmGold.withValues(alpha: 0.45)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_offer_outlined, color: PoshtikamColors.royalPlum),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('₹150/- Off On First Order', style: TextStyle(fontWeight: FontWeight.w700)),
                          Text('Free shipping on orders over ₹1,999/-', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    ref.read(appStateProvider.notifier).completeOnboarding();
                    context.go('/');
                  },
                  child: const Text('Start Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
