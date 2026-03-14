import 'package:flutter/material.dart';

class TColors {
  TColors._();

  // basic colors
  static const Color primary = Color(0xFF2263CC);
  static const Color secondary = Color(0xFFDF4616);
  static const Color accent = Color(0xFFF6F3F3);

  // text colors
  static const Color textPrimary = Color(0xFF2F2E2E);
  static const Color textSecondary = Color(0xFF6A6B6B);
  static const Color textWhite = Colors.white;

  // background colors
  static const Color light = Color(0xFFF8F4F4);
  static const Color dark = Color(0xFF1B1B1C);
  static const Color primaryBackground = Color(0xFFF6F7F8);

  // background container colors
  static const Color lightContainer = Color(0xFFF5F6F8);
  static Color darkContainer = TColors.white.withOpacity(0.1);

  // button colors
  static const Color buttonPrimary = Color(0xFF2263CC);
  static const Color buttonSecondary = Color(0xFF6F6F72);
  static const Color buttonDisabled = Color(0xFF8B8C89);

  // border colors
  static const Color borderPrimary = Color(0xFFD9D9D9);
  static const Color borderSecondary = Color(0xFFE6E6E6);

  // error and validation colors
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF56C00);
  static const Color info = Color(0xFF1976D2);

  // neutral shades
  static const Color black = Color(0xFF232323);
  static const Color darkerGrey = Color(0xFF4F4F4F);
  static const Color darkGrey = Color(0xFF939393);
  static const Color grey = Color(0xFFE0E0E0);
  static const Color softGrey = Color(0xFFF4F4F4);
  static const Color lightGrey = Color(0xFFF9F9F9);
  static const Color white = Color(0xFFFFFFFF);
}