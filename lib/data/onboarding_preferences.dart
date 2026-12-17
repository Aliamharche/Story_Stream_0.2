import 'package:shared_preferences/shared_preferences.dart';

import 'privacy_policy.dart';

class OnboardingPreferences {
  const OnboardingPreferences(this._preferences);

  static const String _completeKey = 'onboarding.complete';
  static const String _acceptedPolicyKey = 'privacy.accepted.version';

  final SharedPreferences _preferences;

  bool get isComplete => _preferences.getBool(_completeKey) ?? false;

  bool get hasAcceptedCurrentPolicy =>
      _preferences.getString(_acceptedPolicyKey) == privacyPolicyVersion;

  Future<void> acceptCurrentPolicy() async {
    await _preferences.setString(_acceptedPolicyKey, privacyPolicyVersion);
  }

  Future<void> complete() async {
    await _preferences.setBool(_completeKey, true);
  }
}
