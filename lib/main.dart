import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/preferences_provider.dart';
import 'features/ads/data/ad_units.dart';
import 'features/ads/data/admob_gateway.dart';
import 'features/ads/presentation/ads_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicense();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        if (AdUnits.areReady)
          adsGatewayProvider.overrideWithValue(const AdMobGateway()),
      ],
      child: const IndianMoneyCalculatorApp(),
    ),
  );
}

void _registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Anek Latin'], text);
  });
}
