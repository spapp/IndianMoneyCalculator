import 'package:decimal/decimal.dart';

import '../entities/input_field.dart';

/// Finds typed values outside a field's limits. Returns a message per field.
class CheckInputs {
  const CheckInputs(this.describe);

  /// Writes a limit the way the field shows it, such as ₹1,50,000 or 12%.
  final String Function(InputField field, Decimal limit) describe;

  Map<String, String> call(
    List<InputField> fields,
    Map<String, String> values,
  ) => {
    for (final field in fields)
      if (field.isNumber && field.isShown(values))
        field.key: ?_problem(field, values[field.key]?.trim() ?? ''),
  };

  String? _problem(InputField field, String text) {
    if (text.isEmpty) return field.optional ? null : 'Enter a number';
    final value = Decimal.tryParse(text);
    if (value == null) return 'Enter a number';
    if (field.kind == InputKind.whole && !value.isInteger) {
      return 'Enter a whole number';
    }
    if (field.min case final min? when value < Decimal.parse(min)) {
      return 'Enter ${describe(field, Decimal.parse(min))} or more';
    }
    if (field.max case final max? when value > Decimal.parse(max)) {
      return 'Enter ${describe(field, Decimal.parse(max))} or less';
    }
    return null;
  }
}
