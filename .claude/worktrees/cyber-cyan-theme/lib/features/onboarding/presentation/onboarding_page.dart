import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/semantic_colors.dart';
import '../../../core/services/analytics_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tasks/data/local/app_database.dart';
import 'onboarding_controller.dart';

/// Binding that provides the [OnboardingController].
class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        settings: Get.find<SettingsDao>(),
        analytics: Get.find<AnalyticsService>(),
        auth: Get.find<AuthController>(),
      ),
    );
  }
}

/// A three-page intro that explains the app and offers account linking.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final OnboardingController _controller = Get.find<OnboardingController>();
  final PageController _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _advance() {
    if (_controller.isLastStep) {
      _finish();
      return;
    }
    _controller.next();
    _pages.nextPage(duration: AppDurations.slow, curve: AppCurves.standard);
  }

  Future<void> _finish() async {
    await _controller.complete();
    Get.offAllNamed<void>(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(l10n.onboardingSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (index) => _controller.step.value = index,
                children: [
                  _OnboardingPane(
                    icon: Icons.task_alt,
                    title: l10n.onboardingTitle1,
                    body: l10n.onboardingBody1,
                  ),
                  _OnboardingPane(
                    icon: Icons.sync_alt,
                    title: l10n.onboardingTitle2,
                    body: l10n.onboardingBody2,
                  ),
                  _OnboardingPane(
                    icon: Icons.verified_user_outlined,
                    title: l10n.onboardingTitle3,
                    body: l10n.onboardingBody3,
                    child: OutlinedButton.icon(
                      onPressed: _controller.linkGoogle,
                      icon: const Icon(Icons.account_circle_outlined, size: 18),
                      label: Text(l10n.onboardingLinkGoogle),
                    ),
                  ),
                ],
              ),
            ),
            _Footer(controller: _controller, onAdvance: _advance),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPane extends StatelessWidget {
  const _OnboardingPane({
    required this.icon,
    required this.title,
    required this.body,
    this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 40, color: palette.accent),
          const SizedBox(height: AppSpacing.xl),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.textSecondary,
            ),
          ),
          if (child != null) ...[const SizedBox(height: AppSpacing.xl), child!],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.controller, required this.onAdvance});

  final OnboardingController controller;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          Obx(
            () => Row(
              children: [
                for (var i = 0; i < OnboardingController.stepCount; i++)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: AppSpacing.sm),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.step.value == i
                          ? palette.accent
                          : palette.hairline,
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Obx(
            () => FilledButton(
              onPressed: onAdvance,
              child: Text(
                controller.isLastStep
                    ? l10n.onboardingDone
                    : l10n.onboardingNext,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
