import 'package:flutter/material.dart';
import '../core/poshtikam_theme.dart';

class PoshtikamLogo extends StatelessWidget {
  final double fontSize;

  const PoshtikamLogo({super.key, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.spa_outlined, color: PoshtikamColors.warmGold, size: 20),
        const SizedBox(width: 6),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
            children: const [
              TextSpan(text: 'पौष्टिक', style: TextStyle(color: PoshtikamColors.royalPlum)),
              TextSpan(text: 'am', style: TextStyle(color: PoshtikamColors.warmGold)),
            ],
          ),
        ),
      ],
    );
  }
}
