import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/ads_gateway.dart';

/// No ads unless `main` supplies a real gateway.
final adsGatewayProvider = Provider<AdsGateway>((ref) => const NoAds());

/// Starts the ad network the first time an ad slot is on screen, so opening
/// the app never waits for it.
final adsReadyProvider = FutureProvider<bool>(
  (ref) => ref.watch(adsGatewayProvider).start(),
);

final adPrivacyChoiceProvider = FutureProvider<bool>((ref) async {
  await ref.watch(adsReadyProvider.future);
  return ref.watch(adsGatewayProvider).needsPrivacyChoice();
});
