import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';
import '../../../shared/utils/clock.dart';
import '../../calculators/domain/entities/calculator.dart';
import '../data/preferences_usage_repository.dart';
import '../domain/entities/calculator_usage.dart';
import '../domain/repositories/usage_repository.dart';
import '../domain/usecases/record_open.dart';

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => PreferencesUsageRepository(ref.watch(preferencesProvider)),
);

final usageProvider = NotifierProvider<UsageNotifier, List<CalculatorUsage>>(
  UsageNotifier.new,
);

class UsageNotifier extends Notifier<List<CalculatorUsage>> {
  @override
  List<CalculatorUsage> build() => ref.watch(usageRepositoryProvider).load();

  Future<void> recordOpen(CalculatorId id) {
    state = const RecordOpen()(state, id, ref.read(clockProvider)());
    return ref.read(usageRepositoryProvider).save(state);
  }

  Future<void> clear() {
    state = const [];
    return ref.read(usageRepositoryProvider).clear();
  }
}
