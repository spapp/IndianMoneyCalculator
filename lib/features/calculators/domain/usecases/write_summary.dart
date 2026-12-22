import '../entities/report.dart';

/// The result as plain text, for messages and email.
class WriteSummary {
  const WriteSummary();

  static const disclaimer =
      'An estimate from the details entered, not financial or tax advice.';

  String call({
    required String title,
    required List<Figure> inputs,
    required CalculationReport report,
  }) => [
    title,
    '',
    '${report.headline.label}: ${report.headline.value}',
    ?report.comment,
    '',
    for (final figure in report.figures) '${figure.label}: ${figure.value}',
    '',
    'Worked out from',
    for (final input in inputs) '${input.label}: ${input.value}',
    if (report.rules case final rules?) ...['', 'Rules: ${rules.period}'],
    '',
    disclaimer,
  ].join('\n');
}
