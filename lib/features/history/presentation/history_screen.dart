import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/indian_format.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/content_width.dart';
import '../../ads/presentation/ad_slot.dart';
import '../../calculators/presentation/calculator_providers.dart';
import '../../calculators/presentation/calculator_style.dart';
import '../domain/saved_calculation.dart';
import 'history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool _onlySaved = false;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);
    final all = history.value ?? const <SavedCalculation>[];
    final shown = _onlySaved
        ? all.where((entry) => entry.isSaved).toList()
        : all;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ContentWidth(
            maxWidth: 640,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final (label, onlySaved) in const [
                      ('Everything', false),
                      ('Saved', true),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        labelStyle: TextStyle(
                          color: _onlySaved == onlySaved
                              ? colors.onPrimary
                              : colors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                        selected: _onlySaved == onlySaved,
                        onSelected: (_) =>
                            setState(() => _onlySaved = onlySaved),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (history.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (history.hasError)
                  const _Message(
                    'Your history can’t be opened right now. The calculators '
                    'still work.',
                  )
                else if (shown.isEmpty)
                  _Message(
                    _onlySaved
                        ? 'Tap Save under a result to keep it here.'
                        : 'Calculations you make will appear here. The last '
                              '${HistoryNotifier.limit} are kept; saved ones '
                              'stay until you delete them.',
                  )
                else
                  for (final entry in shown) _EntryTile(entry),
                const AdSlot(AdKind.native),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
  );
}

class _EntryTile extends ConsumerWidget {
  const _EntryTile(this.entry);

  final SavedCalculation entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = ref.watch(
      calculatorBySlugProvider(entry.calculator.slug),
    );
    if (calculator == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = calculator.colorsOf(context);
    final title = entry.name ?? calculator.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.lg),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.xs,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          leading: CircleAvatar(
            backgroundColor: colors.paper,
            foregroundColor: colors.ink,
            child: Icon(
              entry.isSaved ? Icons.bookmark_rounded : calculator.icon,
            ),
          ),
          title: Text(title),
          subtitle: Text(
            '${entry.resultLabel}: ${entry.resultValue}\n'
            '${IndianFormat.date(entry.updatedAt)}',
          ),
          trailing: IconButton(
            tooltip: 'Delete $title',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref),
          ),
          onTap: () => context.push(
            AppRoutes.calculator(entry.calculator.slug, stored: entry.id),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final history = ref.read(historyProvider.notifier);
    await history.delete(entry.id!);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => history.put(entry),
          ),
        ),
      );
  }
}
