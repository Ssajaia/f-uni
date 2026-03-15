import 'package:flutter/material.dart';

/// Helpers for hex-colour ↔ [Color] conversion.
class ColorUtils {
  ColorUtils._();

  /// Converts a "#RRGGBB" hex string to a [Color].
  static Color fromHex(String hex) {
    final sanitized = hex.replaceAll('#', '');
    return Color(int.parse('FF$sanitized', radix: 16));
  }

  /// Converts a [Color] to a "#RRGGBB" hex string.
  static String toHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Returns black or white depending on which contrasts better with [bg].
  static Color onColor(Color bg) {
    return bg.computeLuminance() > 0.4 ? Colors.black87 : Colors.white;
  }
}
