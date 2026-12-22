import 'package:decimal/decimal.dart';

import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/loan.dart';

const loanNotes = [
  'Interest is charged every month on what you still owe (reducing balance).',
  'The rate stays the same for the whole loan. Most home loan rates in India '
      'are floating, so yours can change.',
  'Banks often round the EMI to a whole rupee, so your last instalment can '
      'differ a little.',
  'Processing fees, insurance and GST on fees are not included.',
];

/// One row a year; each opens to its months.
ReportTable scheduleTable(LoanSchedule schedule) {
  final hasExtra = schedule.instalments.any((row) => row.prepaid.sign > 0);
  final rows = <ReportRow>[];
  final all = schedule.instalments;
  for (var start = 0; start < all.length; start += 12) {
    final end = start + 12 < all.length ? start + 12 : all.length;
    final year = all.sublist(start, end);
    Decimal total(Decimal Function(Instalment row) pick) =>
        year.fold(Decimal.zero, (sum, row) => sum + pick(row));
    rows.add(
      ReportRow(
        _cells(
          'Year ${start ~/ 12 + 1}',
          total((row) => row.principal + row.prepaid),
          total((row) => row.interest),
          year.last.balance,
        ),
        details: [
          for (final row in year)
            _cells(
              'Month ${row.month}',
              row.principal + row.prepaid,
              row.interest,
              row.balance,
            ),
        ],
      ),
    );
  }
  return ReportTable(
    title: 'Payment schedule',
    columns: [
      'Period',
      hasExtra ? 'Loan and extra paid' : 'Loan paid',
      'Interest',
      'Still owed',
    ],
    rows: rows,
  );
}

List<String> _cells(
  String name,
  Decimal paid,
  Decimal interest,
  Decimal left,
) => [
  name,
  IndianFormat.rupees(paid),
  IndianFormat.rupees(interest),
  IndianFormat.rupees(left),
];
