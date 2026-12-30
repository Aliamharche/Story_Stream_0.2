import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_stream/main.dart';
import 'package:story_stream/widgets/story_cover.dart';

Future<void> _pumpFirstLaunch(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(const StoryStreamApp());
  await tester.pumpAndSettle();
}

Future<void> _finishFirstLaunch(WidgetTester tester) async {
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('privacy-policy-accept')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Accept & continue'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Explore without signing in'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Explore without signing in'));
  await tester.pumpAndSettle();
}

Future<void> _scrollPrivacyTo(WidgetTester tester, Finder target) async {
  final policyList = find.byKey(const Key('privacy-policy-scroll'));
  for (var attempt = 0; attempt < 16 && target.evaluate().isEmpty; attempt++) {
    await tester.drag(policyList, const Offset(0, -550));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets(
    'first launch has exactly three steps and gates policy acceptance',
    (tester) async {
      await _pumpFirstLaunch(tester);

      expect(find.text('STEP 1 OF 3'), findsOneWidget);
      expect(find.text('A universe of stories,\nyour way.'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(find.text('### 1. Information We Collect'), findsNothing);
      expect(find.text('1. Information We Collect'), findsOneWidget);
      final contactSection = find.text('12. Contact Us');
      await _scrollPrivacyTo(tester, contactSection);
      expect(contactSection, findsOneWidget);

      await tester.tap(find.text('Accept & continue'));
      await tester.pumpAndSettle();
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Accept & continue'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('privacy-policy-accept')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accept & continue'));
      await tester.pumpAndSettle();
      expect(find.text('STEP 3 OF 3'), findsOneWidget);
      expect(find.text('Create preview account'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
    },
  );

  testWidgets('shows discovery in transparent preview mode', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    expect(find.text('StoryStream'), findsOneWidget);
    expect(find.textContaining('sample stories only'), findsOneWidget);
    expect(find.textContaining('favorite world.'), findsOneWidget);
    expect(find.text('The Glass Orbit').first, findsOneWidget);
  });

  testWidgets('opens a story in the customizable reader', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    final featuredTitle = find.text('The Glass Orbit').first;
    await tester.ensureVisible(featuredTitle);
    await tester.pumpAndSettle();
    await tester.tap(featuredTitle);
    await tester.pumpAndSettle();

    expect(find.text('Chapter 01 · The signal'), findsOneWidget);
    expect(find.text('Customize reading'), findsOneWidget);
    expect(find.text('Generate narration'), findsOneWidget);
    expect(
      find.textContaining('Connect a Python voice service'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Reading appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Reading appearance'), findsOneWidget);
    expect(find.textContaining('Text size'), findsOneWidget);
    await tester.tapAt(const Offset(12, 12));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('story-like-button')));
    await tester.pumpAndSettle();
    expect(find.text('Liked'), findsOneWidget);
    await tester.tap(find.byKey(const Key('story-rating-4')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Rate 4 out of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('story-comment-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'A lovely story.');
    await tester.tap(find.text('Post comment'));
    await tester.pumpAndSettle();
    expect(find.text('A lovely story.'), findsOneWidget);
  });

  testWidgets('shows the profile collection tabs', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    final purchasesTab = find.widgetWithText(ChoiceChip, 'Purchases / Cart');
    await tester.ensureVisible(purchasesTab);
    await tester.pumpAndSettle();
    await tester.tap(purchasesTab);
    await tester.pumpAndSettle();

    expect(find.text('Unlocked library'), findsOneWidget);
    expect(find.text('Cart · 0 items'), findsOneWidget);
    expect(find.text('Checkout unavailable in preview'), findsOneWidget);
  });

  testWidgets('opens profile settings', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Dark appearance'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('Last Updated: 12/16/26'), findsOneWidget);
    final contactEmail = find.text('Email: privacy@storystream.com');
    await _scrollPrivacyTo(tester, contactEmail);
    expect(contactEmail, findsOneWidget);
    await tester.tap(find.byTooltip('Back to settings'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -1800));
    await tester.pumpAndSettle();
    expect(find.text('Account & security'), findsOneWidget);

    final backendReadiness = find.textContaining('No API URL is configured');
    for (
      var attempt = 0;
      attempt < 8 && backendReadiness.evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -550));
      await tester.pumpAndSettle();
    }
    expect(backendReadiness, findsOneWidget);
  });

  testWidgets('saves a draft locally in the library', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Story title'),
      'Moonlit Draft',
    );
    await tester.tap(find.byKey(const Key('story-title-style-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Literary serif'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Synopsis'),
      'A quiet mystery beneath a silver moon.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Story content'),
      'The first paragraph begins beside the old station. A train had been expected at midnight.',
    );
    final coverUrlChoice = find.widgetWithText(ChoiceChip, 'Cover URL');
    await tester.ensureVisible(coverUrlChoice);
    await tester.pumpAndSettle();
    await tester.tap(coverUrlChoice);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'HTTPS cover image URL'),
      'https://example.test/moonlit-cover.jpg',
    );
    final saveDraft = find.text('Save draft');
    await tester.ensureVisible(saveDraft);
    await tester.pumpAndSettle();
    await tester.tap(saveDraft);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved preview'));
    await tester.pumpAndSettle();
    expect(find.text('Moonlit Draft'), findsOneWidget);
    expect(find.text('DRAFT'), findsOneWidget);
    final savedCover = tester.widget<StoryCover>(find.byType(StoryCover).first);
    expect(savedCover.story.coverUrl, 'https://example.test/moonlit-cover.jpg');
    expect(savedCover.story.titleStyle.name, 'literary');
  });

  testWidgets('publishes a mock story into discovery search', (tester) async {
    await _pumpFirstLaunch(tester);
    await _finishFirstLaunch(tester);

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Story title'),
      'Published Preview',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Synopsis'),
      'An audio mystery about a signal at sea.',
    );
    final audioFormat = find.widgetWithText(ChoiceChip, 'Audio');
    await tester.ensureVisible(audioFormat);
    await tester.pumpAndSettle();
    await tester.tap(audioFormat);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Story content'),
      'The radio clicked once before the waves took the sound away.',
    );
    final audioAttachment = find.text('Mock audio attachment');
    await tester.ensureVisible(audioAttachment);
    await tester.pumpAndSettle();
    await tester.tap(audioAttachment);
    await tester.pumpAndSettle();
    final publish = find.text('Publish preview');
    await tester.ensureVisible(publish);
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('story-search')),
      'Published Preview',
    );
    await tester.pumpAndSettle();
    expect(find.text('Published Preview').last, findsOneWidget);
  });
}
