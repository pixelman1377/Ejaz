import 'package:flutter/material.dart';

import 'font_catalog.dart';

class AppTheme {
  const AppTheme._();

  static const Color bg = Color(0xFF0B0D0C);
  static const Color surfaceHigh = Color(0xFF1E2221);
  static const Color stroke = Color(0xFF2A2F2D);
  static const Color cream = Color(0xFFEDE6D6);
  static const Color muted = Color(0xFF9C978D);
  static const Color lightBg = Color(0xFFF6F3EC);
  static const Color lightSurfaceHigh = Color(0xFFEDE8DE);

  /// پوسته از روی رنگ انتخابی کاربر (seed) ساخته می‌شود، اما رنگ‌های خنثی
  /// دستی تعیین شده‌اند تا زمینه و متن در هر دو حالت روشن/تیره آرام و خوانا بماند.
  static ThemeData build({
    required Color seed,
    required String fontKey,
    required Brightness brightness,
  }) {
    final dark = brightness == Brightness.dark;
    final baseScheme =
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness);

    final scheme = baseScheme.copyWith(
      surface: dark ? bg : lightBg,
      onSurface: dark ? cream : const Color(0xFF14181A),
      surfaceContainerHighest: dark ? surfaceHigh : lightSurfaceHigh,
      outline: dark ? stroke : const Color(0xFFD8D2C6),
      outlineVariant: dark ? stroke : const Color(0xFFE2DCD0),
      onSurfaceVariant: dark ? muted : const Color(0xFF6B665D),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );

    final textTheme = applyFontToTextTheme(base.textTheme, fontKey).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle:
            textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? surfaceHigh : Colors.white,
        indicatorColor: scheme.primary.withAlpha(46),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? surfaceHigh : Colors.white,
        hintStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withAlpha(64),
      ),
    );
  }
}