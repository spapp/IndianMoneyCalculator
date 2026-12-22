import 'package:flutter/foundation.dart';

/// AdMob ad units.
///
/// Development builds use Google's public test units, which earn nothing.
/// Store builds show no ads until the real units are passed in with
/// `--dart-define-from-file=ads.json`. The matching AdMob *app* ids go in
/// AndroidManifest.xml and Info.plist: see docs/RELEASE.md.
abstract final class AdUnits {
  static const _androidBanner = String.fromEnvironment('AD_ANDROID_BANNER');
  static const _androidNative = String.fromEnvironment('AD_ANDROID_NATIVE');
  static const _iosBanner = String.fromEnvironment('AD_IOS_BANNER');
  static const _iosNative = String.fromEnvironment('AD_IOS_NATIVE');

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get banner => _pick(
    _isIos ? _iosBanner : _androidBanner,
    test: _isIos
        ? 'ca-app-pub-3940256099942544/2934735716'
        : 'ca-app-pub-3940256099942544/6300978111',
  );

  static String get native => _pick(
    _isIos ? _iosNative : _androidNative,
    test: _isIos
        ? 'ca-app-pub-3940256099942544/3986624511'
        : 'ca-app-pub-3940256099942544/2247696110',
  );

  static bool get areReady => banner.isNotEmpty && native.isNotEmpty;

  static String _pick(String real, {required String test}) =>
      real.isEmpty && !kReleaseMode ? test : real;
}
