import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──────────────────────────────────────────
  static const Color primary = Color(0xFFD62300);
  static const Color primaryLight = Color(0xFFFF5733);
  static const Color primaryDark = Color(0xFF9E1A00);

  // ── Secondary / Flame Colors ──────────────────────────────────────
  static const Color secondary = Color(0xFFFF8732);
  static const Color secondaryLight = Color(0xFFFFAA66);
  static const Color secondaryDark = Color(0xFFCC6A1E);

  // ── Accent / Brown ────────────────────────────────────────────────
  static const Color accent = Color(0xFF502314);
  static const Color accentLight = Color(0xFF7A3D28);
  static const Color accentDark = Color(0xFF2E1209);

  // ── Backgrounds ───────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFFF8F0);
  static const Color backgroundDark = Color(0xFF1A1110);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2C1F1C);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF3A2A26);

  // ── Text Colors ───────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF1C1009);
  static const Color textSecondaryLight = Color(0xFF6B5B50);
  static const Color textPrimaryDark = Color(0xFFFFF5E1);
  static const Color textSecondaryDark = Color(0xFFB8A89E);

  // ── Semantic Colors ───────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFB00020);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFFE3F2FD);

  // ── Gradients ─────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFFD62300), Color(0xFFFF8732), Color(0xFFFFBB33)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1110), Color(0xFF2C1F1C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Misc ──────────────────────────────────────────────────────────
  static const Color divider = Color(0xFFE0D5CC);
  static const Color dividerDark = Color(0xFF4A3A34);
  static const Color shimmerBase = Color(0xFFE0D5CC);
  static const Color shimmerHighlight = Color(0xFFF5EDE5);
  static const Color shadow = Color(0x29000000);
}
