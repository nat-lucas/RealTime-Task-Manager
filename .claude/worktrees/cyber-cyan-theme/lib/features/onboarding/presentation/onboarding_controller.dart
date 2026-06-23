import 'package:get/get.dart';

import '../../../core/services/analytics_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tasks/data/local/app_database.dart';

/// Settings key marking onboarding as complete.
const String kOnboardingCompleteKey = 'onboarding_complete';

/// Drives the intro flow and records completion.
class OnboardingController extends GetxController {
  OnboardingController({
    required SettingsDao settings,
    required AnalyticsService analytics,
    required AuthController auth,
  }) : _settings = settings,
       _analytics = analytics,
       _auth = auth;

  final SettingsDao _settings;
  final AnalyticsService _analytics;
  final AuthController _auth;

  final RxInt step = 0.obs;

  /// Total number of onboarding steps.
  static const int stepCount = 3;

  /// Whether the current step is the last one.
  bool get isLastStep => step.value >= stepCount - 1;

  /// Advances to the next step.
  void next() {
    if (!isLastStep) step.value += 1;
  }

  /// Links a Google account during onboarding.
  Future<void> linkGoogle() => _auth.linkGoogle();

  /// Marks onboarding complete and logs the event.
  Future<void> complete() async {
    await _settings.setValue(kOnboardingCompleteKey, 'true');
    await _analytics.logOnboardingCompleted();
  }

  /// Reads whether onboarding was previously completed.
  static Future<bool> isComplete(SettingsDao settings) async =>
      (await settings.getValue(kOnboardingCompleteKey)) == 'true';
}
