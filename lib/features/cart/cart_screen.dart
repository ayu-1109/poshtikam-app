import 'package:flutter/material.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const double freeShippingThreshold = 1999.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Cart screen ready for quantity controls, ₹1,999 free-shipping progress bar, gift wrap/note attributes, and Checkout Kit handoff.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
