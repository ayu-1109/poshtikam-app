import 'package:flutter/material.dart';

class PoshtikamTheme {
  static const Color accentPurple = Color(0xFF9002A9);
  static const Color actionGreen = Color(0xFF388E3C);
  static const Color saleRed = Color(0xFFF44336);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(0xFFF6F5F7);
  static const Color promoBeige = Color(0xFFF6F1E7);
  static const Color dividerGrey = Color(0xFFE6E3E8);
  static const Color borderGrey = Color(0xFFD9D9D9);
  static const Color textBlack = Color(0xFF141414);

  static const String headerLogoUrl =
      'https://cdn.shopify.com/s/files/1/0731/8441/1822/files/poshtikam_logo.png?v=1770107842';
  static const String bannerLogoUrl =
      'https://cdn.shopify.com/s/files/1/0731/8441/1822/files/logo_banner.png?v=1770107801';

  static const double radius = 8.0;
  static const double freeShippingThreshold = 1999.0;

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: backgroundWhite,
      colorScheme: const ColorScheme.light(
        primary: accentPurple,
        secondary: actionGreen,
        error: saleRed,
        surface: backgroundWhite,
        onPrimary: backgroundWhite,
        onSecondary: backgroundWhite,
        onSurface: textBlack,
      ),
      dividerTheme: const DividerThemeData(
        color: dividerGrey,
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: actionGreen,
          foregroundColor: backgroundWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
