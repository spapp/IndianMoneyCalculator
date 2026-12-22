import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../../shared/widgets/not_found_screen.dart';
import '../../../favorites/presentation/favorite_button.dart';
import '../../../usage/presentation/usage_provider.dart';
import '../../domain/entities/calculator.dart';
import '../calculator_providers.dart';
import '../form_view_model.dart';
import '../widgets/input_form.dart';
import '../widgets/result_actions.dart';
import '../widgets/result_bar.dart';
import '../widgets/result_details.dart';

/// Every calculator uses this screen. [stored] opens a past calculation.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({required this.slug, this.stored, super.key});

  final String slug;
  final int? stored;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  static const _twoColumnWidth = 840.0;

  /// A phone on its side is too short to stack everything.
  static const _sidewaysWidth = 560.0;

  @override
  void initState() {
    super.initState();
    // After the first frame: providers can't change while widgets build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final calculator = ref.read(calculatorBySlugProvider(widget.slug));
      if (calculator == null) return;
      ref.read(usageProvider.notifier).recordOpen(calculator.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final calculator = ref.watch(calculatorBySlugProvider(widget.slug));
    if (calculator == null) return const NotFoundScreen();
    final key = (calculator: calculator.id, stored: widget.stored);
    final report = ref.watch(
      calculatorFormProvider(key).select((state) => state.report),
    );
    final bar = ResultBar(calculator: calculator, report: report);
    final isSideways =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: Text(calculator.name),
        actions: [
          IconButton(
            tooltip: 'Reset',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () {
              FocusScope.of(context).unfocus();
              ref.read(calculatorFormProvider(key).notifier).reset();
            },
          ),
          FavoriteButton(id: calculator.id, name: calculator.name),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inputs = InputForm(formKey: key);
            final details = report == null
                ? const SizedBox.shrink()
                : ResultDetails(
                    calculator: calculator,
                    report: report,
                    actions: ResultActions(
                      calculator: calculator,
                      formKey: key,
                    ),
                  );
            return constraints.maxWidth >=
                    (isSideways ? _sidewaysWidth : _twoColumnWidth)
                ? _wide(inputs, bar, details)
                : _narrow(calculator, inputs, bar, details);
          },
        ),
      ),
    );
  }

  /// Phone: the answer stays at the bottom, above the keyboard.
  Widget _narrow(
    Calculator calculator,
    Widget inputs,
    Widget bar,
    Widget details,
  ) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ContentWidth(
            maxWidth: 560,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xs),
                inputs,
                details,
              ],
            ),
          ),
        ),
      ),
      bar,
    ],
  );

  /// Tablet: inputs on the left, the answer on the right.
  Widget _wide(Widget inputs, Widget bar, Widget details) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: inputs,
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                child: bar,
              ),
              const SizedBox(height: AppSpacing.xl),
              details,
            ],
          ),
        ),
      ),
    ],
  );
}
