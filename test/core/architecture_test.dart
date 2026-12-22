import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('engines and domain code use no package but decimal', () {
    final domain = _dartFiles().where(
      (f) => f.path.contains('/domain/') || f.path.contains('/core/money/'),
    );
    expect(domain, isNotEmpty);
    for (final file in domain) {
      final source = file.readAsStringSync().replaceAll('package:decimal/', '');
      expect(source, isNot(contains('package:')), reason: file.path);
      expect(source, isNot(contains('/data/')), reason: file.path);
      expect(source, isNot(contains('/presentation/')), reason: file.path);
    }
  });

  test('no file grows past 250 lines', () {
    for (final file in _dartFiles()) {
      expect(
        file.readAsLinesSync().length,
        lessThanOrEqualTo(250),
        reason: file.path,
      );
    }
  });

  test('only the ads feature can reach the internet', () {
    for (final file in _dartFiles()) {
      final source = file.readAsStringSync();
      for (final network in ['HttpClient', 'package:http/', 'WebSocket']) {
        expect(source, isNot(contains(network)), reason: file.path);
      }
      if (!file.path.contains('/features/ads/')) {
        expect(source, isNot(contains('google_mobile_ads')), reason: file.path);
      }
    }
  });

  test('no ad on a calculator screen', () {
    final screens = _dartFiles().where(
      (f) => f.path.contains('/features/calculators/'),
    );
    for (final file in screens) {
      expect(
        file.readAsStringSync(),
        isNot(contains('AdSlot')),
        reason: file.path,
      );
    }
  });
}
