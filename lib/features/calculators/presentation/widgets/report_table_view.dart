import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/report.dart';

/// A table that stays closed until asked for. Rows with details open too.
class ReportTableView extends StatefulWidget {
  const ReportTableView({required this.table, super.key});

  final ReportTable table;

  @override
  State<ReportTableView> createState() => _ReportTableViewState();
}

class _ReportTableViewState extends State<ReportTableView> {
  final _openRows = <int>{};
  bool _isOpen = false;

  bool get _hasDetails => widget.table.rows.any((r) => r.details.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: _isOpen,
            child: ListTile(
              title: Text(
                widget.table.title,
                style: theme.textTheme.titleMedium,
              ),
              trailing: Icon(
                _isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              ),
              onTap: () => setState(() => _isOpen = !_isOpen),
            ),
          ),
          if (_isOpen) _table(theme),
        ],
      ),
    );
  }

  Widget _table(ThemeData theme) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _row(
              theme,
              widget.table.columns,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final (index, row) in widget.table.rows.indexed) ...[
              _row(
                theme,
                row.cells,
                style: theme.textTheme.bodyMedium,
                onTap: row.details.isEmpty
                    ? null
                    : () => setState(() {
                        if (!_openRows.remove(index)) {
                          _openRows.add(index);
                        }
                      }),
                isOpen: _openRows.contains(index),
              ),
              if (_openRows.contains(index))
                for (final detail in row.details)
                  _row(
                    theme,
                    detail,
                    style: theme.textTheme.bodySmall,
                    isDetail: true,
                  ),
            ],
          ],
        ),
      ),
    ),
  );

  TableRow _row(
    ThemeData theme,
    List<String> cells, {
    TextStyle? style,
    VoidCallback? onTap,
    bool isOpen = false,
    bool isDetail = false,
  }) => TableRow(
    decoration: BoxDecoration(
      color: isDetail ? theme.colorScheme.surface : null,
      border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
    ),
    children: [
      for (final (column, cell) in cells.indexed)
        if (column == 0 && onTap != null)
          Semantics(
            button: true,
            expanded: isOpen,
            child: InkWell(
              onTap: onTap,
              child: _pad(
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 28),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOpen ? Icons.remove_rounded : Icons.add_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(cell, style: style),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          _pad(
            Text(
              cell,
              style: style?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: column == 0 ? TextAlign.start : TextAlign.end,
            ),
            indent: column == 0 && _hasDetails && isDetail,
          ),
    ],
  );

  static Widget _pad(Widget child, {bool indent = false}) => Padding(
    padding: EdgeInsets.fromLTRB(
      indent ? AppSpacing.xxl : AppSpacing.md,
      10,
      AppSpacing.md,
      10,
    ),
    child: child,
  );
}
