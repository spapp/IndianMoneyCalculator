import 'package:decimal/decimal.dart';

import '../../../../core/money/invalid_input.dart';

enum InputKind { money, percent, whole, number, choice, cashFlows }

class InputOption {
  const InputOption(this.value, this.label, {this.presets = const {}});

  final String value;
  final String label;

  /// Other fields to fill in when this option is chosen.
  final Map<String, String> presets;
}

class SliderRange {
  const SliderRange(this.min, this.max, this.step);

  final double min;
  final double max;
  final double step;
}

/// One thing a calculator asks for. Values are kept as plain text, such as
/// "2500000", so they can be saved and restored exactly.
class InputField {
  const InputField._({
    required this.key,
    required this.label,
    required this.kind,
    required this.initial,
    this.min,
    this.max,
    this.unit = '',
    this.helper,
    this.optional = false,
    this.slider,
    this.options = const [],
    this.shownWhen,
  });

  const InputField.money(
    String key,
    String label,
    String initial, {
    String min = '1',
    String max = '10000000000',
    String? helper,
    bool optional = false,
    SliderRange? slider,
    Map<String, Set<String>>? shownWhen,
  }) : this._(
         key: key,
         label: label,
         kind: InputKind.money,
         initial: initial,
         min: optional ? '0' : min,
         max: max,
         helper: helper,
         optional: optional,
         slider: slider,
         shownWhen: shownWhen,
       );

  const InputField.percent(
    String key,
    String label,
    String initial, {
    String min = '0',
    String max = '100',
    String? helper,
    bool optional = false,
    SliderRange? slider,
    Map<String, Set<String>>? shownWhen,
  }) : this._(
         key: key,
         label: label,
         kind: InputKind.percent,
         initial: initial,
         min: min,
         max: max,
         unit: '%',
         helper: helper,
         optional: optional,
         slider: slider,
         shownWhen: shownWhen,
       );

  const InputField.whole(
    String key,
    String label,
    String initial, {
    required String min,
    required String max,
    String unit = '',
    String? helper,
    bool optional = false,
    SliderRange? slider,
    Map<String, Set<String>>? shownWhen,
  }) : this._(
         key: key,
         label: label,
         kind: InputKind.whole,
         initial: initial,
         min: min,
         max: max,
         unit: unit,
         helper: helper,
         optional: optional,
         slider: slider,
         shownWhen: shownWhen,
       );

  /// Any number, negative and fractional included.
  const InputField.number(
    String key,
    String label,
    String initial, {
    required String min,
    required String max,
    Map<String, Set<String>>? shownWhen,
  }) : this._(
         key: key,
         label: label,
         kind: InputKind.number,
         initial: initial,
         min: min,
         max: max,
         shownWhen: shownWhen,
       );

  const InputField.choice(
    String key,
    String label,
    String initial,
    List<InputOption> options, {
    String? helper,
    Map<String, Set<String>>? shownWhen,
  }) : this._(
         key: key,
         label: label,
         kind: InputKind.choice,
         initial: initial,
         options: options,
         helper: helper,
         shownWhen: shownWhen,
       );

  const InputField.cashFlows(String key, String label, String initial)
    : this._(
        key: key,
        label: label,
        kind: InputKind.cashFlows,
        initial: initial,
      );

  final String key;
  final String label;
  final InputKind kind;
  final String initial;
  final String? min;
  final String? max;
  final String unit;
  final String? helper;

  /// Blank counts as zero.
  final bool optional;
  final SliderRange? slider;
  final List<InputOption> options;

  /// Only asked when every listed choice has one of these values.
  final Map<String, Set<String>>? shownWhen;

  bool isShown(Map<String, String> values) =>
      shownWhen?.entries.every((e) => e.value.contains(values[e.key])) ?? true;

  bool get isNumber => switch (kind) {
    InputKind.money ||
    InputKind.percent ||
    InputKind.whole ||
    InputKind.number => true,
    InputKind.choice || InputKind.cashFlows => false,
  };
}

/// Reads typed values. Bad ones throw [InvalidInput] for their field.
class FormValues {
  const FormValues(this.raw);

  final Map<String, String> raw;

  Decimal number(String key) {
    final text = raw[key]?.trim() ?? '';
    if (text.isEmpty) return Decimal.zero;
    final value = Decimal.tryParse(text);
    if (value == null) throw InvalidInput(key, 'Enter a number');
    return value;
  }

  int whole(String key) {
    final value = number(key);
    if (!value.isInteger) throw InvalidInput(key, 'Enter a whole number');
    return value.toBigInt().toInt();
  }

  String choice(String key) => raw[key] ?? '';

  bool isYes(String key) => raw[key] == 'yes';
}
