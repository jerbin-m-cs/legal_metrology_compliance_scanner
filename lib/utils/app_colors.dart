import 'package:flutter/material.dart';

/// Central color palette for the app.
///
/// Change a color here and it updates everywhere it is used.
class AppColors {
  AppColors._();

  /// Primary brand color. Used for app bars and main buttons.
  static const Color primary = Color(0xFF1E3A8A); // deep blue

  /// Secondary accent. Used for highlights and icons.
  static const Color accent = Color(0xFFF59E0B); // amber

  /// Status colors used for compliance results.
  static const Color compliant = Color(0xFF15803D);       // green
  static const Color potentialViolation = Color(0xFFDC2626); // red
  static const Color review = Color(0xFFB45309);           // orange
  static const Color exempt = Color(0xFF6B7280);           // grey

  /// Neutral background.
  static const Color background = Color(0xFFF9FAFB);

  /// Default text color.
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
}