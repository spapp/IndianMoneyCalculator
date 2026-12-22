import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/system_report_sharer.dart';
import '../domain/report_sharer.dart';

final reportSharerProvider = Provider<ReportSharer>(
  (ref) => const SystemReportSharer(),
);
