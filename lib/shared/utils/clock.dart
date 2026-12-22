import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Clock = DateTime Function();

/// The current time, replaceable in tests.
final clockProvider = Provider<Clock>((ref) => DateTime.now);
