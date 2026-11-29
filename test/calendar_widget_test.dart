import 'dart:convert';
import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:checklist_app/models/checklist_project.dart';
import 'package:checklist_app/services/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder key(String value) => find.byKey(ValueKey(value));

DateTime date(int day) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, day);
}

Finder calendarDay(DateTime date) =>
    key('calendar-day-${date.year}-${date.month}-${date.day}');

Future<void> openCalendar(WidgetTester tester,
    {String theme = 'boi',
    bool mobile = false,
    bool fromNotes = false,
    String language = 'english'}) async {
  final day = date(5);
  final projects = [
    ChecklistProject(
        id: 'first',
        name: 'At the market',
        createdAt: day,
        reminderAt: day.add(const Duration(hours: 12)),
        importance: ProjectImportance.high,
        tasks: List.generate(
            40,
            (i) => ChecklistTask(
                id: 't$i', text: 'Market item $i', isDone: i == 0))),
    ChecklistProject(
        id: 'second', name: 'Library', createdAt: day, calendarDate: day),
  ];
  SharedPreferences.setMockInitialValues({
    'checklist.projects.v1':
        jsonEncode(projects.map((p) => p.toJson()).toList()),
    'checklist.theme.v1': theme,
    'checklist.language.v1': language,
    'checklist.welcome.v1': true,
    'checklist.lastSeenVersion.v1': checklistRelease,
  });
  tester.view.physicalSize =
      mobile ? const Size(380, 760) : const Size(1000, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ChecklistApp());
  await tester.pumpAndSettle();
  if (mobile) {
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
  }
  if (fromNotes) {
    await tester.tap(find.bySemanticsLabel('NOTES'));
    await tester.pumpAndSettle();
  }
  await tester.tap(key('workspace-calendar-button'));
  await tester.pumpAndSettle();
  expect(key('calendar-workspace'), findsOneWidget);
}

void main() {
  testWidgets(
      'calendar previews multiple checklists and opens the selected one',
      (tester) async {
    await openCalendar(tester, mobile: true);
    final cell = calendarDay(date(5));
    expect(find.descendant(of: cell, matching: find.text('At the market')),
        findsOneWidget);
    expect(find.descendant(of: cell, matching: find.text('Library')),
        findsOneWidget);
    expect(
        tester
            .widgetList<ColoredBox>(
                find.descendant(of: cell, matching: find.byType(ColoredBox)))
            .map((b) => b.color),
        contains(const Color(0xFFF3ED23)));
    await tester.tap(cell);
    await tester.pumpAndSettle();
    expect(find.text('Market item 0'), findsOneWidget);
    final tasks = key('calendar-tasks-first');
    await tester.drag(tasks, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(
        tester
            .state<ScrollableState>(
                find.descendant(of: tasks, matching: find.byType(Scrollable)))
            .position
            .pixels,
        greaterThan(0));
    await tester.tap(key('calendar-entry-picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('open it'));
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsWidgets);
    expect(key('calendar-workspace'), findsNothing);
    expect(await LocalStore().loadSelectedProjectId(), 'second');
    expect(tester.state<ScaffoldState>(find.byType(Scaffold)).isDrawerOpen,
        isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'new entry opens the naming dialog and persists its chosen date without an alarm',
      (tester) async {
    await openCalendar(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    final next = DateTime(date(1).year, date(1).month + 1, 2);
    await tester.tap(calendarDay(next));
    await tester.pumpAndSettle();
    expect(find.text('open it'), findsNothing);
    await tester.tap(find.text('new entry'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Garden jobs');
    await tester.tap(key('create-checklist'));
    await tester.pumpAndSettle();
    final store = LocalStore();
    final created = (await store.loadProjects())
        .singleWhere((p) => p.name == 'Garden jobs');
    expect(await store.loadSelectedProjectId(), created.id);
    expect(created.calendarDay, next);
    expect(created.reminderAt, isNull);
    expect(
        store
            .decodeBackup(await store.createBackupBytes())
            .projects
            .last
            .calendarDay,
        next);
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: calendarDay(next), matching: find.text('Garden jobs')),
        findsOneWidget);
  });

  testWidgets(
      'German calendar returns to Notes on back and to Checklist for a new entry',
      (tester) async {
    await openCalendar(tester, fromNotes: true, language: 'german');
    expect(find.text('Kalender'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(key('notes-sidebar'), findsOneWidget);
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    await tester.tap(calendarDay(date(6)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('neuer Eintrag'));
    await tester.pumpAndSettle();
    expect(key('create-checklist'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(key('list-sidebar'), findsOneWidget);
    expect(await LocalStore().loadProjects(), hasLength(2));
  });

  for (final theme in [
    'pencil',
    'pastel',
    'goth',
    'blackMetal',
    'pixel',
    'cyberpunk',
    'sv'
  ]) {
    testWidgets('calendar day cells and popup use $theme on a phone',
        (tester) async {
      await openCalendar(tester, theme: theme, mobile: true);
      final cell = calendarDay(date(5));
      final size = tester.getSize(cell);
      expect(size.width, greaterThan(46));
      expect(size.height, greaterThan(80));
      await tester.tap(cell);
      await tester.pumpAndSettle();
      expect(key('calendar-day-popup'), findsOneWidget);
      expect(find.text('open it'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  test(
      'reminder changes move an entry and removing it restores its calendar date',
      () {
    final project = ChecklistProject(
        id: 'a', name: 'A', createdAt: date(1), calendarDate: date(2));
    project.reminderAt = date(8).toUtc();
    expect(project.calendarDay, date(8));
    project.reminderAt = null;
    expect(project.calendarDay, date(2));
    expect(
        ChecklistProject.fromJson(
                {'id': 'old', 'name': 'Old', 'createdAt': '2026-01-01'})
            .calendarDay,
        isNull);
  });
}
