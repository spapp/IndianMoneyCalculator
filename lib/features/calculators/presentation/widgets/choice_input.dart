import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/input_field.dart';

class ChoiceInput extends StatelessWidget {
  const ChoiceInput({
    required this.field,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final InputField field;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(field.label, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final option in field.options)
              ChoiceChip(
                key: ValueKey('${field.key}-${option.value}'),
                label: Text(option.label),
                labelStyle: TextStyle(
                  color: option.value == value
                      ? colors.onPrimary
                      : colors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                selected: option.value == value,
                onSelected: (_) => onChanged(option.value),
              ),
          ],
        ),
        if (field.helper case final helper?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              helper,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
