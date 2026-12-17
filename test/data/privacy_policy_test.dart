import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/privacy_policy.dart';

void main() {
  test(
    'preserves the provided policy date, all twelve headings, and contact',
    () {
      expect(privacyPolicyText, startsWith('Privacy Policy\nStoryStream\n'));
      expect(privacyPolicyText, contains('Last Updated: 12/16/26'));
      for (var section = 1; section <= 12; section++) {
        expect(privacyPolicyText, contains('### $section.'));
      }
      expect(privacyPolicyText, contains('Email: privacy@storystream.com'));
      expect(privacyPolicyText, contains('Meknes, Morocco'));
    },
  );
}
