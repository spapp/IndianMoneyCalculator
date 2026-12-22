import '../../calculators/domain/entities/report.dart';

/// Everything needed to write a result down outside the app.
class SharedReport {
  const SharedReport({
    required this.title,
    required this.inputs,
    required this.report,
    required this.createdOn,
  });

  final String title;
  final List<Figure> inputs;
  final CalculationReport report;
  final String createdOn;
}

/// Where the share sheet points on a tablet.
typedef ShareOrigin = ({double left, double top, double width, double height});

abstract interface class ReportSharer {
  Future<void> shareText(SharedReport report, ShareOrigin? origin);

  Future<void> sharePdf(SharedReport report, ShareOrigin? origin);

  Future<void> printPdf(SharedReport report);
}
