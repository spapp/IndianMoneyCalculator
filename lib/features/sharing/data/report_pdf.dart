import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../calculators/domain/entities/report.dart';
import '../../calculators/domain/usecases/write_summary.dart';
import '../domain/report_sharer.dart';

/// Lays a result out on A4 pages. The font has to be embedded: the fonts built
/// into PDF have no ₹.
class ReportPdf {
  const ReportPdf({required this.regular, required this.bold});

  final ByteData regular;
  final ByteData bold;

  static const _ink = PdfColor.fromInt(0xFF0B4560);
  static const _grey = PdfColor.fromInt(0xFF4B565B);
  static const _line = PdfColor.fromInt(0xFFD3DADB);
  static const _paper = PdfColor.fromInt(0xFFE3EFF4);

  Future<Uint8List> build(SharedReport shared, {required String appName}) {
    final document = pw.Document(
      title: shared.title,
      creator: appName,
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(regular),
        bold: pw.Font.ttf(bold),
      ),
    );
    final report = shared.report;
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        maxPages: 60,
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12),
          child: pw.Text(
            '$appName · ${shared.createdOn} · '
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: _grey),
          ),
        ),
        build: (context) => [
          pw.Text(
            shared.title,
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          pw.SizedBox(height: 12),
          _headline(report),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _figures('Result', report.figures)),
              pw.SizedBox(width: 24),
              pw.Expanded(child: _figures('You entered', shared.inputs)),
            ],
          ),
          for (final table in report.tables) ...[
            _heading(table.title),
            _table(table),
          ],
          _heading('What this assumes'),
          for (final note in report.notes) _note(note),
          if (report.rules case final rules?) ...[
            _heading('Rules used'),
            _note(rules.period),
            _note('${rules.source}. Checked ${rules.checked}.'),
            if (rules.warning case final warning?) _note(warning),
          ],
          pw.SizedBox(height: 8),
          _note(WriteSummary.disclaimer),
        ],
      ),
    );
    return document.save();
  }

  pw.Widget _headline(CalculationReport report) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.all(16),
    decoration: const pw.BoxDecoration(
      color: _paper,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          report.headline.label,
          style: const pw.TextStyle(fontSize: 12, color: _ink),
        ),
        pw.Text(
          report.headline.value,
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        if (report.comment case final comment?)
          pw.Text(comment, style: const pw.TextStyle(fontSize: 11)),
      ],
    ),
  );

  pw.Widget _heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: _ink,
      ),
    ),
  );

  pw.Widget _note(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Text(
      text,
      style: const pw.TextStyle(fontSize: 9.5, color: _grey),
    ),
  );

  pw.Widget _figures(String title, List<Figure> figures) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      _heading(title),
      for (final figure in figures)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  figure.label,
                  style: const pw.TextStyle(fontSize: 10, color: _grey),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Text(
                figure.value,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: figure.isTotal
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  /// Yearly rows only: a 30-year schedule by month would be ten pages.
  pw.Widget _table(ReportTable table) => pw.TableHelper.fromTextArray(
    headers: table.columns,
    data: [for (final row in table.rows) row.cells],
    border: null,
    headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
    cellStyle: const pw.TextStyle(fontSize: 9),
    headerDecoration: const pw.BoxDecoration(color: _paper),
    rowDecoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
    ),
    cellPadding: const pw.EdgeInsets.symmetric(vertical: 3.4, horizontal: 6),
    cellAlignments: {
      0: pw.Alignment.centerLeft,
      for (var i = 1; i < table.columns.length; i++)
        i: pw.Alignment.centerRight,
    },
  );
}
