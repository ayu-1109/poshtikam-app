import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_router.dart';
import 'core/poshtikam_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PoshtikamApp()));
}

class PoshtikamApp extends StatelessWidget {
  const PoshtikamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Poshtikam',
      debugShowCheckedModeBanner: false,
      theme: PoshtikamTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
