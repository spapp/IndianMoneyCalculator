import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../domain/ads_gateway.dart';

class AdMobGateway implements AdsGateway {
  const AdMobGateway();

  @override
  Future<bool> start() async {
    try {
      await _askConsentIfNeeded();
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      await MobileAds.instance.initialize();
      return true;
    } on Exception catch (error) {
      debugPrint('Ads did not start: $error');
      return false;
    }
  }

  /// Google's own form. It appears only where the law asks for it.
  Future<void> _askConsentIfNeeded() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
      (_) => finish(),
    );
    return done.future;
  }

  @override
  Future<bool> needsPrivacyChoice() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> showPrivacyChoice() {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => done.complete());
    return done.future;
  }
}
