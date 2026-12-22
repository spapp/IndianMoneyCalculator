import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/theme/app_theme.dart';
import 'package:indian_money_calculator/core/theme/note_colors.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('$name text is readable (WCAG AA, 4.5:1)', () {
      for (final pair in theme.extension<NoteColors>()!.all) {
        expect(_contrast(pair.paper, pair.ink), greaterThanOrEqualTo(4.5));
      }
      final colors = theme.colorScheme;
      for (final (background, text) in [
        (colors.surface, colors.onSurface),
        (colors.surface, colors.onSurfaceVariant),
        (colors.surfaceContainerLowest, colors.onSurfaceVariant),
        (colors.primary, colors.onPrimary),
      ]) {
        expect(_contrast(background, text), greaterThanOrEqualTo(4.5));
      }
    });
  }
}
