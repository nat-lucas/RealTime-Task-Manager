import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/semantic_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../theme/theme_controller.dart';
import 'settings_controller.dart';

/// User preferences: appearance, privacy, data, and account.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            _AppearanceSection(),
            SizedBox(height: AppSpacing.xl),
            _PrivacySection(),
            SizedBox(height: AppSpacing.xl),
            _DataSection(),
            SizedBox(height: AppSpacing.xl),
            _AccountSection(),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: context.palette.textSecondary),
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Get.find<ThemeController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(l10n.settingsTheme),
        Obx(
          () => SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
            ],
            selected: {theme.themeMode.value},
            showSelectedIcon: false,
            onSelectionChanged: (set) => theme.setMode(set.first),
          ),
        ),
      ],
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.find<SettingsController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(l10n.settingsPrivacy),
        Obx(
          () => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsAnalytics),
            value: !controller.analyticsOptOut.value,
            onChanged: (value) => controller.setAnalyticsOptOut(!value),
          ),
        ),
      ],
    );
  }
}

class _DataSection extends StatelessWidget {
  const _DataSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.find<SettingsController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(l10n.settingsData),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.download_outlined),
          title: Text(l10n.settingsExport),
          onTap: () async {
            final json = await controller.exportData();
            if (!context.mounted) return;
            await _showExport(context, json);
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.delete_outline, color: context.palette.danger),
          title: Text(l10n.settingsDeleteAccount),
          onTap: () => _confirmDelete(context, controller),
        ),
      ],
    );
  }

  Future<void> _showExport(BuildContext context, String json) {
    final l10n = AppLocalizations.of(context);
    return Get.dialog<void>(
      AlertDialog(
        title: Text(l10n.exportTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              Get.back<void>();
              Get.snackbar('', l10n.exportCopied);
            },
            child: Text(l10n.exportCopy),
          ),
          FilledButton(
            onPressed: () => Get.back<void>(),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, SettingsController controller) {
    final l10n = AppLocalizations.of(context);
    Get.dialog<void>(
      AlertDialog(
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () {
              Get.back<void>();
              controller.deleteAccount();
            },
            child: Text(l10n.settingsDeleteAccount),
          ),
        ],
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = Get.find<AuthController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(l10n.settingsAccount),
        Obx(() {
          final user = auth.user.value;
          final linked = user != null && !user.isAnonymous;
          return Text(
            linked ? l10n.accountSignedIn : l10n.accountAnonymous,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.palette.textSecondary,
            ),
          );
        }),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          children: [
            OutlinedButton(
              onPressed: auth.linkGoogle,
              child: Text(l10n.settingsLinkGoogle),
            ),
            OutlinedButton(
              onPressed: auth.linkApple,
              child: Text(l10n.settingsLinkApple),
            ),
          ],
        ),
      ],
    );
  }
}
