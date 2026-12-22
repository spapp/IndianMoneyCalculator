import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/app.dart';
import 'package:indian_money_calculator/core/router/app_router.dart';
import 'package:indian_money_calculator/core/storage/preferences_provider.dart';
import 'package:indian_money_calculator/features/history/presentation/history_provider.dart';
import 'package:indian_money_calculator/features/sharing/presentation/sharing_provider.dart';
import 'package:indian_money_calculator/shared/utils/clock.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Starts the real app on a phone-sized screen with [saved] already stored.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
  Brightness brightness = Brightness.light,
  MemoryHistory? history,
  FakeSharer? sharer,
  DateTime? now,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  SharedPreferences.setMockInitialValues(saved);
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      historyRepositoryProvider.overrideWithValue(history ?? MemoryHistory()),
      reportSharerProvider.overrideWithValue(sharer ?? FakeSharer()),
      clockProvider.overrideWithValue(() => now ?? DateTime(2026, 12, 22, 10)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const IndianMoneyCalculatorApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

extension AppNavigation on ProviderContainer {
  void go(String location) => read(routerProvider).go(location);
}

/// Lets the pause before a calculation is stored run out.
Future<void> letHistorySave(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
