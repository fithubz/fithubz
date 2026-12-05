import 'package:flutter/material.dart';

/// Central color palette of FitHubz: near-black surfaces with a teal accent.
///
/// Every color in the app comes from here, so the whole look
/// can be changed in one place.
abstract final class AppColors {
  // Backgrounds, from darkest to lightest
  static const background = Color(0xFF0A0A0B);
  static const surface = Color(0xFF151517);
  static const surfaceHigh = Color(0xFF1E1E21);
  static const surfaceHighest = Color(0xFF2A2A2E);

  // Accent (teal #257D80)
  static const accent = Color(0xFF257D80);
  static const accentDeep = Color(0xFF1B5F61);

  /// A lighter teal for small text and icons on the dark background,
  /// where the main teal would be too dark to read easily.
  static const accentBright = Color(0xFF5BC0C3);

  /// Text and icons on top of the teal accent.
  static const onAccent = Color(0xFFFFFFFF);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9A9AA3);

  // Lines
  static const divider = Color(0xFF26262A);

  // Feedback
  static const error = Color(0xFFFF6B6B);

  /// Teal gradient for highlights.
  static const accentGradient = LinearGradient(
    colors: [accent, accentDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dark gradient for cards with a hint of teal in the corner.
  static const heroGradient = LinearGradient(
    colors: [Color(0xFF0E2A2B), surface, surface],
    stops: [0, 0.55, 1],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}
