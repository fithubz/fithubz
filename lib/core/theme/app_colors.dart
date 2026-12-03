import 'package:flutter/material.dart';

/// Central color palette of FitHubz.
///
/// Every color in the app comes from here, so the whole look
/// can be changed in one place.
abstract final class AppColors {
  // Backgrounds
  static const background = Color(0xFF0E0E11);
  static const surface = Color(0xFF18181C);
  static const surfaceHigh = Color(0xFF232328);

  // Accent (coral -> orange)
  static const accent = Color(0xFFFF4D6D);
  static const accentOrange = Color(0xFFFF8A5B);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9A9AA3);

  // Lines
  static const divider = Color(0xFF2A2A30);

  // Feedback
  static const error = Color(0xFFFF6B6B);

  /// The signature FitHubz gradient, used for the start button and highlights.
  static const accentGradient = LinearGradient(
    colors: [accent, accentOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
