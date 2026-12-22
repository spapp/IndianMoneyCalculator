import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sqlite_history_repository.dart';
import '../domain/saved_calculation.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => SqliteHistoryRepository(),
);

final historyProvider =
    AsyncNotifierProvider<HistoryNotifier, List<SavedCalculation>>(
      HistoryNotifier.new,
      // A failing database should show the error, not spin.
      retry: (_, _) => null,
    );

class HistoryNotifier extends AsyncNotifier<List<SavedCalculation>> {
  /// Unnamed calculations beyond this many are dropped, oldest first.
  static const limit = 100;

  HistoryRepository get _repository => ref.read(historyRepositoryProvider);

  @override
  Future<List<SavedCalculation>> build() =>
      ref.watch(historyRepositoryProvider).load();

  /// Stores a calculation and returns its id, or null if the phone couldn't
  /// (for example when its storage is full). The calculators keep working.
  Future<int?> put(SavedCalculation calculation) async {
    try {
      final id = await _repository.put(calculation);
      if (!calculation.isSaved) await _repository.trimHistory(keep: limit);
      await _reload();
      return id;
    } on Exception catch (error) {
      debugPrint('History was not saved: $error');
      return null;
    }
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await _reload();
  }

  Future<void> clearHistory() async {
    await _repository.trimHistory(keep: 0);
    await _reload();
  }

  Future<void> _reload() async {
    if (!ref.mounted) return;
    final entries = await _repository.load();
    if (ref.mounted) state = AsyncData(entries);
  }
}
