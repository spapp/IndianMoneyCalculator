import 'package:flutter/material.dart';

import '../../../../core/format/indian_format.dart';
import '../../../../core/money/money_math.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../investments/domain/cash_flow_text.dart';
import '../../../investments/domain/return_rates.dart';
import 'indian_number_formatter.dart';

/// A list of dated amounts, for XIRR.
class CashFlowInput extends StatelessWidget {
  const CashFlowInput({
    required this.value,
    required this.today,
    required this.onChanged,
    this.error,
    super.key,
  });

  final String value;
  final DateTime today;
  final ValueChanged<String> onChanged;
  final String? error;

  static const _maxRows = 60;

  @override
  Widget build(BuildContext context) {
    final flows = CashFlowText.read(value);
    final theme = Theme.of(context);
    void put(int index, CashFlow flow) =>
        onChanged(CashFlowText.write([...flows]..[index] = flow));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, flow) in flows.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _FlowRow(
              key: ValueKey('flow-$index-of-${flows.length}'),
              number: index + 1,
              flow: flow,
              today: today,
              onChanged: (flow) => put(index, flow),
              onRemove: flows.length <= 2
                  ? null
                  : () => onChanged(
                      CashFlowText.write([...flows]..removeAt(index)),
                    ),
            ),
          ),
        if (error case final error?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        if (flows.length < _maxRows)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => onChanged(
                CashFlowText.write([...flows, CashFlow(today, dec('-10000'))]),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add an amount'),
            ),
          ),
      ],
    );
  }
}

class _FlowRow extends StatefulWidget {
  const _FlowRow({
    required this.number,
    required this.flow,
    required this.today,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int number;
  final CashFlow flow;
  final DateTime today;
  final ValueChanged<CashFlow> onChanged;
  final VoidCallback? onRemove;

  @override
  State<_FlowRow> createState() => _FlowRowState();
}

class _FlowRowState extends State<_FlowRow> {
  static const _formatter = IndianNumberFormatter();

  late final _amount = TextEditingController(
    text: IndianNumberFormatter.group('${widget.flow.amount.abs()}'),
  );

  /// Kept here because an empty amount has no sign of its own.
  late bool _isReceived = widget.flow.amount > zero;

  @override
  void didUpdateWidget(_FlowRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final typed = _formatter.clean(_amount.text);
    final amount = widget.flow.amount.abs();
    if (amount != zero) _isReceived = widget.flow.amount > zero;
    if (dec(typed.isEmpty || typed == '.' ? '0' : typed) != amount) {
      _amount.text = IndianNumberFormatter.group('$amount');
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _change({DateTime? date, String? amount, bool? received}) {
    if (received != null) setState(() => _isReceived = received);
    final text = _formatter.clean(amount ?? _amount.text);
    final size = dec(text.isEmpty || text == '.' ? '0' : text);
    widget.onChanged(
      CashFlow(date ?? widget.flow.date, _isReceived ? size : -size),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.flow.date,
      firstDate: DateTime(1970),
      lastDate: DateTime(widget.today.year + 50),
    );
    if (picked != null) _change(date: picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(IndianFormat.date(widget.flow.date)),
                    ),
                  ),
                ),
                if (widget.onRemove case final remove?)
                  IconButton(
                    onPressed: remove,
                    tooltip: 'Remove amount ${widget.number}',
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [_formatter],
              decoration: InputDecoration(
                labelText: 'Amount ${widget.number}',
                prefixText: '₹ ',
              ),
              onChanged: (text) => _change(amount: text),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final (label, received) in const [
                  ('Invested', false),
                  ('Received', true),
                ])
                  ChoiceChip(
                    label: Text(label),
                    labelStyle: TextStyle(
                      color: _isReceived == received
                          ? colors.onPrimary
                          : colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    selected: _isReceived == received,
                    onSelected: (_) => _change(received: received),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
