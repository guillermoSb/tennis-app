import 'package:flutter/material.dart';

/// Centralised colour tokens for the app.
///
/// The palette is built around the brand green `#65C556`. We keep a full tonal
/// ramp for the brand colour plus a cool-neutral grey ramp so the UI can stay
/// calm and "neutral" — leaning on greys for structure and reserving the green
/// for accents, primary actions and the live prediction feedback.
abstract final class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Brand — green ramp around #65C556
  // ---------------------------------------------------------------------------
  static const Color brand50 = Color(0xFFEFF9EC);
  static const Color brand100 = Color(0xFFD6F0CE);
  static const Color brand200 = Color(0xFFB8E6AC);
  static const Color brand300 = Color(0xFF97DB87);
  static const Color brand400 = Color(0xFF7DD06D);
  static const Color brand500 = Color(0xFF65C556); // base brand
  static const Color brand600 = Color(0xFF4FA844);
  static const Color brand700 = Color(0xFF3D8634);
  static const Color brand800 = Color(0xFF2D6426);
  static const Color brand900 = Color(0xFF1E441A);

  /// The single source-of-truth brand seed.
  static const Color brand = brand500;

  // ---------------------------------------------------------------------------
  // Neutral — cool grey ramp (faintly green-tinted to sit with the brand)
  // ---------------------------------------------------------------------------
  static const Color neutral0 = Color(0xFFFFFFFF);
  static const Color neutral50 = Color(0xFFF7F8F7);
  static const Color neutral100 = Color(0xFFEEF0EE);
  static const Color neutral200 = Color(0xFFE0E3E0);
  static const Color neutral300 = Color(0xFFC8CCC8);
  static const Color neutral400 = Color(0xFF9BA09B);
  static const Color neutral500 = Color(0xFF6E736E);
  static const Color neutral600 = Color(0xFF4F544F);
  static const Color neutral700 = Color(0xFF3A3E3A);
  static const Color neutral800 = Color(0xFF262926);
  static const Color neutral900 = Color(0xFF141614);

  // ---------------------------------------------------------------------------
  // Semantic
  // ---------------------------------------------------------------------------
  static const Color success = brand600;
  static const Color warning = Color(0xFFE0A526);
  static const Color danger = Color(0xFFD15B4A);
  static const Color info = Color(0xFF4A82D1);

  /// Side-of-the-net accents for the per-set picker (player 1 vs player 2).
  static const Color side1 = brand600;
  static const Color side2 = Color(0xFF4A82D1);
}
