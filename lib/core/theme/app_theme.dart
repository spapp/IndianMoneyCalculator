import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'note_colors.dart';

abstract final class AppTheme {
  static const fontFamily = 'AnekLatin';

  static final light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF0B4560)).copyWith(
      primary: const Color(0xFF0B4560),
      onPrimary: Colors.white,
      surface: const Color(0xFFF2F4F3),
      onSurface: const Color(0xFF171D20),
      onSurfaceVariant: const Color(0xFF4B565B),
      surfaceContainerLowest: Colors.white,
      surfaceContainerHigh: Colors.white,
      outlineVariant: const Color(0xFFD3DADB),
    ),
    NoteColors.light,
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B4560),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFA5DCF2),
      onPrimary: const Color(0xFF062C3E),
      surface: const Color(0xFF0F1416),
      onSurface: const Color(0xFFE7ECED),
      onSurfaceVariant: const Color(0xFFAEBABE),
      surfaceContainerLowest: const Color(0xFF171E21),
      surfaceContainerHigh: const Color(0xFF1B2326),
      outlineVariant: const Color(0xFF333E42),
    ),
    NoteColors.dark,
  );

  static ThemeData _build(ColorScheme colors, NoteColors notes) {
    final base = ThemeData(
      colorScheme: colors,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: colors.surface,
      extensions: [notes],
    );
    final text = base.textTheme;
    return base.copyWith(
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.1,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: text.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.4),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.35),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        border: _fieldBorder(colors.outlineVariant),
        enabledBorder: _fieldBorder(colors.outlineVariant),
        focusedBorder: _fieldBorder(colors.primary, width: 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerLowest,
        selectedColor: colors.primary,
        side: BorderSide(color: colors.outlineVariant),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        borderSide: BorderSide(color: color, width: width),
      );
}
