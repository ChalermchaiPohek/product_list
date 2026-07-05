import 'package:flutter/material.dart';

/// Palette lifted straight from the "Warm Market" design, shared across the
/// catalog screens.
abstract class WmColors {
  const WmColors._();

  static const Color cream = Color(0xFFFBF6F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF2B2622);
  static const Color coral = Color(0xFFEC5E3D);
  static const Color muted = Color(0xFF8A8078);
  static const Color faint = Color(0xFFA89E96);
  static const Color body = Color(0xFF6E655D);
  static const Color thumb = Color(0xFFF1E9E1);
  static const Color hero = Color(0xFFF1E9E1);
  static const Color avatar = Color(0xFFF1E3D6);
  static const Color avatarText = Color(0xFFC6784E);
  static const Color star = Color(0xFFF5A623);
  static const Color discountBg = Color(0xFFE7F3EC);
  static const Color discountText = Color(0xFF2E9E6B);
  static const Color coralWash = Color(0xFFFBEDE6);
  static const Color ratingWash = Color(0xFFFFF3EE);
  static const Color hairline = Color(0xFFEEE1D6);
  static const Color emptyIcon = Color(0xFFC6B7A8);
  static const Color pageDot = Color(0xFFD8CABB);
  static const Color clearBg = Color(0xFFE7DDD1);
  static const Color skeletonBase = Color(0xFFEFE7DF);
  static const Color skeletonHi = Color(0xFFF8F2EB);

  /// Soft ink shadow tints reused by cards, fields and chips. Kept `const`
  /// (Color.fromRGBO) so they can live in `const` BoxShadow lists.
  static const Color shadowSoft = Color.fromRGBO(43, 38, 34, 0.05);
  static const Color shadowCard = Color.fromRGBO(43, 38, 34, 0.06);
}
