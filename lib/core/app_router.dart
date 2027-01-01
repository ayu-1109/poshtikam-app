import 'package:go_router/go_router.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/product/product_detail_screen.dart';
import '../features/gifting/gifting_screen.dart';
import '../features/account/account_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const AppShell(initialIndex: 0),
    ),
    GoRoute(
      path: '/collections',
      builder: (context, state) => const AppShell(initialIndex: 1),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const AppShell(initialIndex: 2),
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const AppShell(initialIndex: 3),
    ),
    GoRoute(
      path: '/product/:handle',
      builder: (context, state) => ProductDetailScreen(
        handle: state.pathParameters['handle'] ?? 'dubai-chocolate-dates',
      ),
    ),
    GoRoute(
      path: '/gifting',
      builder: (context, state) => const GiftingScreen(),
    ),
    GoRoute(
      path: '/account',
      builder: (context, state) => const AccountScreen(),
    ),
  ],
);
