import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/content_width.dart';
import '../../ads/presentation/ads_provider.dart';
import '../../history/presentation/history_provider.dart';
import '../../usage/presentation/usage_provider.dart';
import '../domain/entities/theme_preference.dart';
import 'theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUsage = ref.watch(usageProvider).isNotEmpty;
    final hasHistory =
        ref.watch(historyProvider).value?.any((entry) => !entry.isSaved) ??
        false;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: ContentWidth(
            maxWidth: 560,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Heading('Appearance'),
                RadioGroup<ThemePreference>(
                  groupValue: ref.watch(themePreferenceProvider),
                  onChanged: (preference) {
                    if (preference == null) return;
                    ref
                        .read(themePreferenceProvider.notifier)
                        .select(preference);
                  },
                  child: Column(
                    children: [
                      for (final preference in ThemePreference.values)
                        RadioListTile<ThemePreference>(
                          value: preference,
                          title: Text(preference.label),
                        ),
                    ],
                  ),
                ),
                const _Heading('Your activity'),
                ListTile(
                  enabled: hasUsage,
                  title: const Text('Clear recent and most used'),
                  subtitle: Text(
                    hasUsage ? 'Your favourites stay' : 'Nothing to clear yet',
                  ),
                  onTap: () => _clearUsage(context, ref),
                ),
                ListTile(
                  enabled: hasHistory,
                  title: const Text('Clear history'),
                  subtitle: Text(
                    hasHistory
                        ? 'Calculations you saved stay'
                        : 'Nothing to clear yet',
                  ),
                  onTap: () => _clearHistory(context, ref),
                ),
                if (ref.watch(adPrivacyChoiceProvider).value ?? false)
                  ListTile(
                    title: const Text('Ad privacy choices'),
                    onTap: () =>
                        ref.read(adsGatewayProvider).showPrivacyChoice(),
                  ),
                const _Heading('About'),
                const ListTile(
                  title: Text(AppInfo.name),
                  subtitle: Text('Version ${AppInfo.version}'),
                ),
                ListTile(
                  title: const Text('Open-source licences'),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: AppInfo.name,
                    applicationVersion: AppInfo.version,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(historyProvider.notifier).clearHistory();
    messenger.showSnackBar(const SnackBar(content: Text('History cleared')));
  }

  Future<void> _clearUsage(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(usageProvider.notifier).clear();
    messenger.showSnackBar(
      const SnackBar(content: Text('Recent and most used cleared')),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
