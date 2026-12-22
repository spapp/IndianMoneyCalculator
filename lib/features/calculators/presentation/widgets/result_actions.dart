import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format/indian_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/utils/clock.dart';
import '../../../sharing/domain/report_sharer.dart';
import '../../../sharing/presentation/sharing_provider.dart';
import '../../domain/entities/calculator.dart';
import '../form_view_model.dart';
import 'save_dialog.dart';

class ResultActions extends ConsumerStatefulWidget {
  const ResultActions({
    required this.calculator,
    required this.formKey,
    super.key,
  });

  final Calculator calculator;
  final FormKey formKey;

  @override
  ConsumerState<ResultActions> createState() => _ResultActionsState();
}

class _ResultActionsState extends ConsumerState<ResultActions> {
  bool _isBusy = false;

  Future<void> _send(
    Future<void> Function(ReportSharer sharer, SharedReport report) action,
  ) async {
    final state = ref.read(calculatorFormProvider(widget.formKey));
    final report = state.report;
    if (report == null || _isBusy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    try {
      await action(
        ref.read(reportSharerProvider),
        SharedReport(
          title: '${widget.calculator.name} calculation',
          inputs: state.inputs,
          report: report,
          createdOn: IndianFormat.date(ref.read(clockProvider)()),
        ),
      );
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('That didn’t work. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  ShareOrigin? _origin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final place = box.localToGlobal(Offset.zero);
    return (
      left: place.dx,
      top: place.dy,
      width: box.size.width,
      height: box.size.height,
    );
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final model = ref.read(calculatorFormProvider(widget.formKey).notifier);
    final name = await askForName(context, suggestion: widget.calculator.name);
    if (name == null) return;
    final saved = await model.save(name);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Saved as “$name”' : 'It couldn’t be saved on this phone.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      _button(Icons.bookmark_add_outlined, 'Save', _save),
      _button(
        Icons.share_outlined,
        'Share',
        () => _send((sharer, report) => sharer.shareText(report, _origin())),
      ),
      _button(
        Icons.picture_as_pdf_outlined,
        'PDF',
        () => _send((sharer, report) => sharer.sharePdf(report, _origin())),
      ),
      _button(
        Icons.print_outlined,
        'Print',
        () => _send((sharer, report) => sharer.printPdf(report)),
      ),
    ],
  );

  Widget _button(IconData icon, String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: _isBusy ? null : onPressed,
        icon: Icon(icon),
        label: Text(label),
      );
}
