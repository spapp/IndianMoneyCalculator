// Draws the real screens to .backup/shots, without a phone:
//   flutter test --update-goldens tool/screenshots.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/history/domain/saved_calculation.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/pump_app.dart';

const _saved = {
  'usage':
      '{"emi":{"count":5,"last":4000},"gst":{"count":3,"last":3000},'
      '"sip":{"count":1,"last":2000}}',
  'favorites': ['emi', 'income-tax'],
};

const _tall = Size(390, 1900);
const _tablet = Size(1180, 820);

SavedCalculation _entry(
  CalculatorId id,
  String label,
  String value, [
  String? name,
]) => SavedCalculation(
  calculator: id,
  values: const {},
  resultLabel: label,
  resultValue: value,
  updatedAt: DateTime(2026, 12, 21, 23 - id.index),
  name: name,
);

Future<void> _loadFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font in (family['fonts']! as List<Object?>)) {
      final asset = (font! as Map<String, Object?>)['asset']! as String;
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final (name, path, saved, brightness, size, scale) in [
    ('first-run', '/', <String, Object>{}, Brightness.light, _tall, 1.0),
    ('dashboard', '/', _saved, Brightness.light, null, 1.0),
    ('dashboard-dark', '/', _saved, Brightness.dark, null, 1.0),
    ('emi', '/calculator/emi', _saved, Brightness.light, _tall, 1.0),
    ('schedule', '/calculator/emi', _saved, Brightness.light, _tall, 1.0),
    ('emi-dark', '/calculator/emi', _saved, Brightness.dark, _tall, 1.0),
    ('sip', '/calculator/sip', _saved, Brightness.light, _tall, 1.0),
    ('tax', '/calculator/income-tax', _saved, Brightness.light, _tall, 1.0),
    ('gst', '/calculator/gst', _saved, Brightness.dark, _tall, 1.0),
    ('xirr', '/calculator/xirr', _saved, Brightness.light, _tall, 1.0),
    ('ppf', '/calculator/ppf', _saved, Brightness.light, _tall, 1.0),
    (
      'in-hand',
      '/calculator/in-hand-salary',
      _saved,
      Brightness.light,
      _tall,
      1.0,
    ),
    ('history', '/history', _saved, Brightness.light, null, 1.0),
    ('settings', '/settings', _saved, Brightness.dark, null, 1.0),
    ('large-text', '/calculator/emi', _saved, Brightness.light, null, 2.0),
    ('tablet', '/calculator/sip', _saved, Brightness.light, _tablet, 1.0),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final container = await pumpApp(
        tester,
        saved: saved,
        brightness: brightness,
        history: MemoryHistory([
          _entry(CalculatorId.emi, 'Monthly EMI', '₹43,391', 'Flat in Surat'),
          _entry(CalculatorId.gst, 'Price with GST', '₹1,180'),
          _entry(
            CalculatorId.sip,
            'Estimated value after 15 years',
            '₹50,45,760',
          ),
        ]),
        size: size ?? const Size(390, 844),
        textScale: scale,
      );
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = (size ?? const Size(390, 844)) * 2;
      container.go(path);
      await tester.pumpAndSettle();
      if (name == 'schedule') {
        for (final text in ['Payment schedule', 'Year 1']) {
          await tester.ensureVisible(find.text(text));
          await tester.pumpAndSettle();
          await tester.tap(find.text(text));
          await tester.pumpAndSettle();
        }
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../.backup/shots/$name.png'),
      );
      debugDisableShadows = true;
    });
  }
}
