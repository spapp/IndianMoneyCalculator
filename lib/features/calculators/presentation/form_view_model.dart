import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/indian_format.dart';
import '../../../core/money/invalid_input.dart';
import '../../../shared/utils/clock.dart';
import '../../history/domain/saved_calculation.dart';
import '../../history/presentation/history_provider.dart';
import '../domain/entities/calculator.dart';
import '../domain/entities/calculator_form.dart';
import '../domain/entities/input_field.dart';
import '../domain/entities/report.dart';
import '../domain/usecases/check_inputs.dart';
import 'calculator_providers.dart';

/// Which calculator, and which stored calculation to start from.
typedef FormKey = ({CalculatorId calculator, int? stored});

@immutable
class CalculatorFormState {
  const CalculatorFormState({
    required this.fields,
    required this.values,
    required this.errors,
    required this.report,
  });

  /// Only the fields that apply to the current choices.
  final List<InputField> fields;
  final Map<String, String> values;
  final Map<String, String> errors;

  /// Null while an input needs fixing.
  final CalculationReport? report;

  /// Each input as shown to a person, for sharing.
  List<Figure> get inputs => [
    for (final field in fields)
      if (describeValue(field, values[field.key] ?? '') case final text?)
        Figure(field.label, text),
  ];
}

/// The value the way a person writes it, or null when there is nothing to say.
String? describeValue(InputField field, String text) {
  if (field.kind == InputKind.cashFlows) return null;
  if (field.kind == InputKind.choice) {
    return field.options.where((o) => o.value == text).firstOrNull?.label;
  }
  final value = Decimal.tryParse(text);
  return value == null ? null : describeNumber(field, value);
}

String describeNumber(InputField field, Decimal value) => switch (field.kind) {
  InputKind.money => IndianFormat.exactRupees(value),
  InputKind.percent => IndianFormat.percent(value),
  _ => IndianFormat.number(value),
};

final calculatorFormProvider = NotifierProvider.autoDispose
    .family<CalculatorFormNotifier, CalculatorFormState, FormKey>(
      CalculatorFormNotifier.new,
    );

/// Keeps the inputs, works out the result after every change, and stores it
/// in the history once the user pauses.
class CalculatorFormNotifier extends Notifier<CalculatorFormState> {
  CalculatorFormNotifier(this.key);

  final FormKey key;

  static const _pause = Duration(milliseconds: 1500);

  late CalculatorForm _form;
  late DateTime _today;
  late List<InputField> _allFields;
  late HistoryNotifier _history;
  Timer? _timer;
  SavedCalculation? _waiting;

  /// The history entry this visit writes to.
  int? _entryId;

  @override
  CalculatorFormState build() {
    _form = ref.watch(calculatorFormsProvider)[key.calculator]!;
    _today = ref.read(clockProvider)();
    _allFields = _form.fields(_today);
    _history = ref.read(historyProvider.notifier);
    ref.onDispose(_flush);
    final stored = ref
        .read(historyProvider)
        .value
        ?.where((entry) => entry.id == key.stored)
        .firstOrNull;
    return _work({..._defaults(), ...?stored?.values});
  }

  Map<String, String> _defaults() => {
    for (final field in _allFields) field.key: field.initial,
  };

  void change(String fieldKey, String value) {
    if (state.values[fieldKey] == value) return;
    final field = _allFields.firstWhere((f) => f.key == fieldKey);
    final option = field.options.where((o) => o.value == value).firstOrNull;
    state = _work({...state.values, ...?option?.presets, fieldKey: value});
    _storeSoon();
  }

  void reset() {
    _timer?.cancel();
    _waiting = null;
    _entryId = null;
    state = _work(_defaults());
  }

  /// Saves under [name] so it never expires. False if it couldn't be stored.
  Future<bool> save(String name) async {
    final entry = _entry()?.copyWith(name: name);
    if (entry == null) return false;
    _timer?.cancel();
    _waiting = null;
    // A saved copy stands on its own; later changes make new history.
    _entryId = null;
    return await _history.put(entry) != null;
  }

  CalculatorFormState _work(Map<String, String> values) {
    final shown = _allFields.where((f) => f.isShown(values)).toList();
    final errors = CheckInputs(describeNumber)(shown, values);
    CalculationReport? report;
    if (errors.isEmpty) {
      try {
        report = _form.calculate(FormValues(values), _today);
      } on InvalidInput catch (problem) {
        final isShown = shown.any((field) => field.key == problem.field);
        errors[isShown ? problem.field : shown.first.key] = problem.message;
      }
    }
    return CalculatorFormState(
      fields: shown,
      values: Map.unmodifiable(values),
      errors: Map.unmodifiable(errors),
      report: report,
    );
  }

  SavedCalculation? _entry() {
    final report = state.report;
    if (report == null) return null;
    return SavedCalculation(
      id: _entryId,
      calculator: key.calculator,
      values: state.values,
      resultLabel: report.headline.label,
      resultValue: report.headline.value,
      updatedAt: ref.read(clockProvider)(),
    );
  }

  void _storeSoon() {
    _timer?.cancel();
    _waiting = _entry();
    if (_waiting != null) _timer = Timer(_pause, _flush);
  }

  /// Runs after a pause, and when the user leaves the calculator.
  void _flush() {
    _timer?.cancel();
    final entry = _waiting;
    _waiting = null;
    if (entry == null) return;
    // Providers can't be used while one is being disposed, so wait a moment.
    final history = _history;
    scheduleMicrotask(() async {
      final id = await history.put(entry);
      if (ref.mounted && id != null && entry.id == _entryId) _entryId = id;
    });
  }
}
