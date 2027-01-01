import 'package:flutter/material.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collections')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Ready to wire ShopifyQueries.getCollections for all 14 Poshtikam collections.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
