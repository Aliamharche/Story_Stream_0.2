import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/main.dart';

void main() {
  testWidgets('shows discovery in transparent preview mode', (tester) async {
    await tester.pumpWidget(const StoryStreamApp());

    expect(find.text('StoryStream'), findsOneWidget);
    expect(find.textContaining('sample stories only'), findsOneWidget);
    expect(find.textContaining('favorite world.'), findsOneWidget);
    expect(find.text('The Glass Orbit').first, findsOneWidget);
  });

  testWidgets('opens a story in the customizable reader', (tester) async {
    await tester.pumpWidget(const StoryStreamApp());

    final featuredTitle = find.text('The Glass Orbit').first;
    await tester.ensureVisible(featuredTitle);
    await tester.pumpAndSettle();
    await tester.tap(featuredTitle);
    await tester.pumpAndSettle();

    expect(find.text('Chapter 01 · The signal'), findsOneWidget);
    expect(find.text('Customize reading'), findsOneWidget);
    expect(find.textContaining('no audio stream is connected'), findsOneWidget);

    await tester.tap(find.byTooltip('Reading appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Reading appearance'), findsOneWidget);
    expect(find.textContaining('Text size'), findsOneWidget);
  });

  testWidgets('shows the profile collection tabs', (tester) async {
    await tester.pumpWidget(const StoryStreamApp());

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
    await tester.pumpWidget(const StoryStreamApp());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Dark appearance'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Account & security'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.textContaining('No API URL is configured'), findsOneWidget);
  });
}
