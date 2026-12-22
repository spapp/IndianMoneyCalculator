import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/input_field.dart';
import 'indian_number_formatter.dart';

/// A number box with an optional slider. Both change the same value.
class NumberInput extends StatefulWidget {
  const NumberInput({
    required this.field,
    required this.value,
    required this.onChanged,
    this.error,
    super.key,
  });

  final InputField field;

  /// Plain text, without commas.
  final String value;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  State<NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<NumberInput> {
  late final _formatter = IndianNumberFormatter(
    allowDecimal: widget.field.kind != InputKind.whole,
    allowNegative: widget.field.kind == InputKind.number,
  );
  late final _controller = TextEditingController(
    text: IndianNumberFormatter.group(widget.value),
  );

  @override
  void didUpdateWidget(NumberInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Changed from outside: the slider, a preset or Reset.
    if (_formatter.clean(_controller.text) != widget.value) {
      _controller.text = IndianNumberFormatter.group(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: ValueKey('input-${field.key}'),
          controller: _controller,
          keyboardType: TextInputType.numberWithOptions(
            decimal: field.kind != InputKind.whole,
            signed: field.kind == InputKind.number,
          ),
          textInputAction: TextInputAction.next,
          inputFormatters: [_formatter],
          style: Theme.of(context).textTheme.titleLarge,
          decoration: InputDecoration(
            labelText: field.label,
            helperText: field.helper,
            helperMaxLines: 4,
            errorText: widget.error,
            errorMaxLines: 3,
            prefixText: field.kind == InputKind.money ? '₹ ' : null,
            suffixText: field.unit.isEmpty ? null : field.unit,
          ),
          onChanged: (text) => widget.onChanged(_formatter.clean(text)),
        ),
        if (field.slider case final range?) _slider(range),
      ],
    );
  }

  Widget _slider(SliderRange range) {
    final typed = double.tryParse(widget.value) ?? range.min;
    final value = typed.clamp(range.min, range.max);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Slider(
        min: range.min,
        max: range.max,
        value: value,
        semanticFormatterCallback: (value) =>
            '${widget.field.label} ${_text(value, range)}',
        onChanged: (value) => widget.onChanged(_text(value, range)),
      ),
    );
  }

  /// Snaps to the step, counted from zero so amounts stay round.
  static String _text(double value, SliderRange range) {
    final snapped = ((value / range.step).round() * range.step).clamp(
      range.min,
      range.max,
    );
    final text = snapped.toStringAsFixed(2);
    return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
  }
}
