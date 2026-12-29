import 'package:flutter/material.dart';

/// Unified Deutschy Design System tokens.
///
/// Every redesigned screen and shared chrome widget pulls its colors,
/// spacing, corner radii, and text styles from here so the app shares one
/// cohesive visual language.
abstract final class DS {
  // ── Spacing scale ──────────────────────────────────────────────────────────
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;

  // ── Corner radii ───────────────────────────────────────────────────────────
  static const double rSm = 8.0;
  static const double rMd = 12.0;
  static const double rLg = 16.0;
  static const double rXl = 24.0;

  // ── Brand & semantic colors ────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF6B35);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);

  // Light palette
  static const Color lightBg = Color(0xFFFFFDF9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF5F3EF);
  static const Color lightTextPrimary = Color(0xFF171717);
  static const Color lightTextSecondary = Color(0xFF737373);
  static const Color lightBorder = Color(0xFFEAEAEA);

  // Dark palette
  static const Color darkBg = Color(0xFF0F0F12);
  static const Color darkSurface = Color(0xFF18181D);
  static const Color darkSurfaceMuted = Color(0xFF23232B);
  static const Color darkTextPrimary = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF2A2A33);

  // ── Theme-aware accessors ──────────────────────────────────────────────────
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      isDark(context) ? darkBg : lightBg;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color surfaceMuted(BuildContext context) =>
      isDark(context) ? darkSurfaceMuted : lightSurfaceMuted;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  // ── Standard card decoration ───────────────────────────────────────────────
  static BoxDecoration card(BuildContext context, {double radius = rLg}) {
    final dark = isDark(context);
    return BoxDecoration(
      color: dark ? darkSurface : lightSurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: dark ? darkBorder : lightBorder,
        width: 1,
      ),
      boxShadow: dark
          ? const []
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  // ── Typography scale ───────────────────────────────────────────────────────
  static TextStyle display(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -1.5,
        color: color ?? textPrimary(context),
      );

  static TextStyle heading(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.4,
        color: color ?? textPrimary(context),
      );

  static TextStyle subheading(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.1,
        color: color ?? textPrimary(context),
      );

  static TextStyle body(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color ?? textSecondary(context),
      );

  static TextStyle caption(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: color ?? textSecondary(context),
      );

  static TextStyle label(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: color ?? textSecondary(context),
      );
}
