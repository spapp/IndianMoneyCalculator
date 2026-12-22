/// The ad network. The app must work the same when every call does nothing.
abstract interface class AdsGateway {
  /// Asks for consent where the law needs it, then starts the network. True
  /// if ads may be shown.
  Future<bool> start();

  /// Whether the person must be able to change their ad privacy choice.
  Future<bool> needsPrivacyChoice();

  Future<void> showPrivacyChoice();
}

/// Used in tests, and in store builds until real ad units are set.
class NoAds implements AdsGateway {
  const NoAds();

  @override
  Future<bool> start() async => false;

  @override
  Future<bool> needsPrivacyChoice() async => false;

  @override
  Future<void> showPrivacyChoice() async {}
}
