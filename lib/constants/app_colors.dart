import 'package:flutter/material.dart';

/// Production color system supporting dark and light themes.
class AppColors {
  AppColors._();

  // ── Primary ─────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF6B35);
  static const Color primaryLight = Color(0xFFFF8F60);
  static const Color primaryDark = Color(0xFFE85A25);

  // ── Accent ──────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFFFAB40);
  static const Color accentLight = Color(0xFFFFD180);

  // ── Nutrition ───────────────────────────────────────────────────────────
  static const Color calories = Color(0xFFFF6B6B);
  static const Color protein = Color(0xFF4ECDC4);
  static const Color carbs = Color(0xFFFFE66D);
  static const Color fat = Color(0xFFFF8A5C);
  static const Color fiber = Color(0xFF95E1D3);

  // ── Status ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);

  // ── Tags ────────────────────────────────────────────────────────────────
  static const Color vegan = Color(0xFF27AE60);
  static const Color glutenFree = Color(0xFF8E44AD);
  static const Color dairyFree = Color(0xFF2980B9);

  // ── Gradients (shared) ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Theme-aware helpers ────────────────────────────────────────────────

  static Color scaffold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0D1B2A)
          : const Color(0xFFF5F6FA);

  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1B2838)
          : Colors.white;

  static Color surface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF233447)
          : const Color(0xFFE8EAF0);

  static Color bottomNavBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF152232)
          : Colors.white;

  static Color inputFill(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E2D3D)
          : const Color(0xFFF0F1F5);

  static Color dividerColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2A3A4A)
          : const Color(0xFFE0E0E0);

  static Color textPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFF0F0F0)
          : const Color(0xFF1A1A2E);

  static Color textSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFAAB8C2)
          : const Color(0xFF5A6577);

  static Color textHint(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF657786)
          : const Color(0xFF9CA3AF);

  static LinearGradient splashGradient(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const LinearGradient(
              colors: [Color(0xFF0D1B2A), Color(0xFF162640), Color(0xFF0D1B2A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            )
          : const LinearGradient(
              colors: [Color(0xFFF5F6FA), Color(0xFFFFFFFF), Color(0xFFF5F6FA)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            );
}
