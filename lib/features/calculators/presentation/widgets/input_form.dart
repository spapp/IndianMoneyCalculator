import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/utils/clock.dart';
import '../../domain/entities/input_field.dart';
import '../form_view_model.dart';
import 'cash_flow_input.dart';
import 'choice_input.dart';
import 'number_input.dart';

/// Draws whatever fields the calculator asks for.
class InputForm extends ConsumerWidget {
  const InputForm({required this.formKey, super.key});

  final FormKey formKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorFormProvider(formKey));
    final model = ref.read(calculatorFormProvider(formKey).notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in state.fields)
          Padding(
            key: ValueKey(field.key),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            child: switch (field.kind) {
              InputKind.choice => ChoiceInput(
                field: field,
                value: state.values[field.key] ?? '',
                onChanged: (value) => model.change(field.key, value),
              ),
              InputKind.cashFlows => CashFlowInput(
                value: state.values[field.key] ?? '',
                today: ref.read(clockProvider)(),
                error: state.errors[field.key],
                onChanged: (value) => model.change(field.key, value),
              ),
              _ => NumberInput(
                field: field,
                value: state.values[field.key] ?? '',
                error: state.errors[field.key],
                onChanged: (value) => model.change(field.key, value),
              ),
            },
          ),
      ],
    );
  }
}
