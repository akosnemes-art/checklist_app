import 'dart:convert';

import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openClock(WidgetTester tester,
    {String theme = 'pastel',
    String language = 'english',
    bool use24Hours = false,
    Size viewport = const Size(390, 720),
    double textScale = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = viewport;
  tester.platformDispatcher.alwaysUse24HourFormatTestValue = use24Hours;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({
    'checklist.welcome.v1': true,
    'checklist.lastSeenVersion.v1': checklistRelease,
    'checklist.theme.v1': theme,
    'checklist.language.v1': language,
    'checklist.projects.v1':
        '[{"id":"project","name":"Appointment","createdAt":"2026-11-10T11:00:00","reminderAt":"2099-11-17T01:57:00","tasks":[]}]',
  });
  await tester.pumpWidget(const ChecklistApp());
  await tester.pumpAndSettle();
  await _tap(tester, _key('checklist-reminder-button'));
  await _tap(tester, _key('checklist-reminder-time'));
}

Future<DateTime> _storedReminder() async {
  final prefs = await SharedPreferences.getInstance();
  final projects =
      jsonDecode(prefs.getString('checklist.projects.v1')!) as List;
  return DateTime.parse(projects.single['reminderAt'] as String);
}

void main() {
  testWidgets(
      'Blue milk engraves the hour, colon and minutes and saves dial input',
      (tester) async {
    await _openClock(tester, use24Hours: true);
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(_key('milk-time-picker'), findsOneWidget);
    for (final value in ['01', ':', '57']) {
      expect(tester.widget<CustomPaint>(_key('milk-engraved-$value')).painter,
          isNotNull);
    }
    await _tap(tester, _key('milk-clock-hour-13'));
    await _tap(tester, _key('milk-clock-minute-25'));
    expect(_key('milk-engraved-13'), findsOneWidget);
    expect(_key('milk-engraved-25'), findsOneWidget);
    await _tap(tester, _key('milk-time-confirm'));
    await _tap(tester, _key('save-checklist-reminder'));
    expect(await _storedReminder(), DateTime(2099, 11, 17, 13, 25));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Blue milk accepts and validates 12-hour keyboard input',
      (tester) async {
    await _openClock(tester, viewport: const Size(330, 590), textScale: 1.4);
    final action = _key('milk-time-mode-toggle');
    await _tap(tester, action);
    final hour = _key('milk-time-input-hour');
    final minute = _key('milk-time-input-minute');
    expect(hour, findsOneWidget);
    await tester.enterText(hour, '15');
    await tester.enterText(minute, '08');
    await _tap(tester, _key('milk-time-confirm'));
    expect(find.text('Enter a valid time'), findsOneWidget);
    await tester.enterText(hour, '11');
    await _tap(tester, find.widgetWithText(ChoiceChip, 'PM'));
    await _tap(tester, action);
    expect(_key('milk-engraved-11'), findsOneWidget);
    expect(_key('milk-engraved-08'), findsOneWidget);
    await _tap(tester, _key('milk-time-confirm'));
    await _tap(tester, _key('save-checklist-reminder'));
    expect(await _storedReminder(), DateTime(2099, 11, 17, 23, 8));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Blue milk honors locale clock conventions and cancellation',
      (tester) async {
    await _openClock(tester, language: 'german');
    expect(_key('milk-clock-hour-13'), findsOneWidget);
    final clock = _key('milk-time-picker');
    final labels = MaterialLocalizations.of(tester.element(clock));
    await _tap(tester, _key('milk-clock-hour-23'));
    await _tap(
        tester,
        find.descendant(
            of: clock,
            matching:
                find.widgetWithText(TextButton, labels.cancelButtonLabel)));
    expect(clock, findsNothing);
    expect(_key('checklist-reminder-dialog'), findsOneWidget);
    expect(await _storedReminder(), DateTime(2099, 11, 17, 1, 57));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Blue milk Settings opens immediately under reduced motion',
      (tester) async {
    await _openClock(tester);
    await _tap(tester, find.widgetWithText(TextButton, 'Cancel'));
    await _tap(tester, find.widgetWithText(TextButton, 'cancel'));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('open menu'));
    await _tap(tester, _key('settings-toggle'));
    await _tap(tester, _key('settings-themes'));
    expect(_key('theme-pastel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Pencil keeps the standard Flutter time picker', (tester) async {
    await _openClock(tester, theme: 'pencil');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    expect(_key('milk-time-picker'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
