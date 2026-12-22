import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/theme/app_spacing.dart';
import '../data/ad_units.dart';
import 'ads_provider.dart';

enum AdKind { banner, native }

/// A place an ad may appear. Takes no room until an ad has loaded, and stays
/// empty when offline. Never put one on a calculator screen: a test checks.
class AdSlot extends ConsumerWidget {
  const AdSlot(this.kind, {super.key});

  final AdKind kind;

  static const _width = 320.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReady = ref.watch(adsReadyProvider).value ?? false;
    if (!isReady) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < _width
          ? const SizedBox.shrink()
          : _LoadedAd(kind: kind),
    );
  }
}

class _LoadedAd extends StatefulWidget {
  const _LoadedAd({required this.kind});

  final AdKind kind;

  @override
  State<_LoadedAd> createState() => _LoadedAdState();
}

class _LoadedAdState extends State<_LoadedAd> {
  AdWithView? _ad;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _ad = switch (widget.kind) {
      AdKind.banner => BannerAd(
        adUnitId: AdUnits.banner,
        size: AdSize.largeBanner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => _show(),
          onAdFailedToLoad: (ad, _) => _drop(ad),
        ),
      ),
      AdKind.native => NativeAd(
        adUnitId: AdUnits.native,
        request: const AdRequest(),
        nativeTemplateStyle: NativeTemplateStyle(
          templateType: TemplateType.small,
        ),
        listener: NativeAdListener(
          onAdLoaded: (_) => _show(),
          onAdFailedToLoad: (ad, _) => _drop(ad),
        ),
      ),
    };
    _ad!.load();
  }

  void _show() {
    if (mounted) setState(() => _isLoaded = true);
  }

  void _drop(Ad ad) {
    ad.dispose();
    _ad = null;
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_isLoaded) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        children: [
          Text(
            'Advertisement',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: AdSlot._width,
            height: 100,
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}
