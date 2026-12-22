import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0A0F1E);
  static const surface = Color(0xFF111827);
  static const surface2 = Color(0xFF1A2235);
  static const accent = Color(0xFF5EB6FF);       // softer blue (was #00D4FF)
  static const blueDeep = Color(0xFF2A7ED1);     // deep blue for EVA orb gradient
  static const purple = Color(0xFF7C3AED);
  static const green = Color(0xFF10B981);
  static const red = Color(0xFFEF4444);
  static const amber = Color(0xFFFFB05C);        // warm amber for lit rooms
  static const text = Color(0xFFF1F5F9);
  static const textSecondary = Color(0xFF94A3B8);
  static const border = Color(0xFF1E2D45);

  // Glass morphism tokens
  static const glassWhite = Color(0x14FFFFFF);
  static const glassBorder = Color(0x1AFFFFFF);
  static const accentGlow = Color(0x405EB6FF);
  static const glassBackground = Color(0x0DFFFFFF);
  static const glassStrong = Color(0x1EFFFFFF);

  // Deterministic per-device accent color (hash of device name)
  static const _palette = [
    Color(0xFF5EB6FF), // soft blue
    Color(0xFF7C3AED), // purple
    Color(0xFF10B981), // green
    Color(0xFFFFB05C), // amber
    Color(0xFF3B82F6), // blue
    Color(0xFFEC4899), // pink
  ];

  static Color deviceAccent(String name) =>
      _palette[name.hashCode.abs() % _palette.length];
}
