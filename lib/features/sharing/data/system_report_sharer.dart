import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_info.dart';
import '../../calculators/domain/usecases/write_summary.dart';
import '../domain/report_sharer.dart';
import 'report_pdf.dart';

/// Uses the phone's own share sheet and print screen.
class SystemReportSharer implements ReportSharer {
  const SystemReportSharer();

  @override
  Future<void> shareText(SharedReport report, ShareOrigin? origin) =>
      SharePlus.instance.share(
        ShareParams(
          title: report.title,
          subject: report.title,
          text: const WriteSummary()(
            title: report.title,
            inputs: report.inputs,
            report: report.report,
          ),
          sharePositionOrigin: _rect(origin),
        ),
      );

  @override
  Future<void> sharePdf(SharedReport report, ShareOrigin? origin) async {
    await Printing.sharePdf(
      bytes: await _pdf(report),
      filename: '${_fileName(report.title)}.pdf',
      bounds: _rect(origin),
    );
  }

  @override
  Future<void> printPdf(SharedReport report) async {
    final bytes = await _pdf(report);
    await Printing.layoutPdf(
      name: _fileName(report.title),
      onLayout: (_) => bytes,
    );
  }

  static Future<Uint8List> _pdf(SharedReport report) async => ReportPdf(
    regular: await rootBundle.load('assets/fonts/AnekLatin-Regular.ttf'),
    bold: await rootBundle.load('assets/fonts/AnekLatin-Bold.ttf'),
  ).build(report, appName: AppInfo.name);

  static String _fileName(String title) =>
      title.replaceAll(RegExp('[^A-Za-z0-9]+'), '-').toLowerCase();

  static Rect? _rect(ShareOrigin? origin) => origin == null
      ? null
      : Rect.fromLTWH(origin.left, origin.top, origin.width, origin.height);
}
