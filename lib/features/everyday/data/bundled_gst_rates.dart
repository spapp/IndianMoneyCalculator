import '../../../core/money/money_math.dart';
import '../domain/gst.dart';

/// The main GST rates. 12% and 28% ended for most goods on 21 September 2025;
/// pan masala and tobacco stayed at 28% until 31 January 2026.
class BundledGstRates implements GstRatesRepository {
  const BundledGstRates();

  static final _start = DateTime(2017, 7);
  static final _reform = DateTime(2025, 9, 22);
  static final _lastOldDay = DateTime(2025, 9, 21);

  static final _rates = [
    GstRateRule(rate: dec('5'), from: _start, to: null),
    GstRateRule(rate: dec('18'), from: _start, to: null),
    GstRateRule(rate: dec('40'), from: _reform, to: null),
    GstRateRule(rate: dec('12'), from: _start, to: _lastOldDay),
    GstRateRule(rate: dec('28'), from: _start, to: _lastOldDay),
  ];

  @override
  List<GstRateRule> get rates => _rates;

  @override
  String get source =>
      'CBIC notifications 9/2025 and 10/2025, Central Tax (Rate)';

  @override
  DateTime get checkedOn => DateTime(2026, 12, 22);
}
