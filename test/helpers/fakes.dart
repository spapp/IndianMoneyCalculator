import 'package:indian_money_calculator/features/history/domain/saved_calculation.dart';
import 'package:indian_money_calculator/features/sharing/domain/report_sharer.dart';

/// Keeps history in memory, so screen tests don't need a database.
class MemoryHistory implements HistoryRepository {
  MemoryHistory([List<SavedCalculation> start = const []]) {
    for (final entry in start) {
      put(entry);
    }
  }

  final entries = <int, SavedCalculation>{};
  bool isBroken = false;
  int _nextId = 1;

  void _check() {
    if (isBroken) throw Exception('disk full');
  }

  @override
  Future<List<SavedCalculation>> load() async {
    _check();
    return entries.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<int> put(SavedCalculation calculation) async {
    _check();
    final id = calculation.id ?? _nextId++;
    entries[id] = calculation.copyWith(id: id);
    return id;
  }

  @override
  Future<void> delete(int id) async => entries.remove(id);

  @override
  Future<void> trimHistory({required int keep}) async {
    final unnamed = (await load()).where((entry) => !entry.isSaved);
    for (final entry in unnamed.skip(keep).toList()) {
      entries.remove(entry.id);
    }
  }
}

class FakeSharer implements ReportSharer {
  final shared = <(String, SharedReport)>[];
  bool isBroken = false;

  Future<void> _record(String kind, SharedReport report) async {
    if (isBroken) throw Exception('no app to share with');
    shared.add((kind, report));
  }

  @override
  Future<void> shareText(SharedReport report, ShareOrigin? origin) =>
      _record('text', report);

  @override
  Future<void> sharePdf(SharedReport report, ShareOrigin? origin) =>
      _record('pdf', report);

  @override
  Future<void> printPdf(SharedReport report) => _record('print', report);
}
