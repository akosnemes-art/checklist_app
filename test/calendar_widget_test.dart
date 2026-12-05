import 'dart:convert';
import 'dart:typed_data';
import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:checklist_app/models/calendar_backup.dart';
import 'package:checklist_app/models/calendar_entry.dart';
import 'package:checklist_app/models/checklist_project.dart';
import 'package:checklist_app/services/local_store.dart';
import 'package:checklist_app/services/reminder_service.dart';
import 'package:file_picker/file_picker.dart';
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
    String language = 'english',
    String? view,
    Size? viewport,
    Map<String, int>? colours,
    DateTime? initialDate,
    DateTime? firstReminder,
    bool navigate = true,
    List<CalendarEntry> entries = const []}) async {
  final day = date(5);
  final projects = [
    ChecklistProject(
        id: 'first',
        name: 'At the market',
        createdAt: day,
        reminderAt: firstReminder ?? day.add(const Duration(hours: 12)),
        importance: ProjectImportance.high,
        tasks: List.generate(
            40,
            (i) => ChecklistTask(
                id: 't$i', text: 'Market item $i', isDone: i == 0))),
    ChecklistProject(
        id: 'second', name: 'Library', createdAt: day, calendarDate: day),
    ChecklistProject(
      id: 'separate',
      name: 'Service the car',
      createdAt: day,
      calendarDate: date(9),
      reminderAt: date(19).add(const Duration(hours: 10)),
      importance: ProjectImportance.low,
    ),
  ];
  SharedPreferences.setMockInitialValues({
    'checklist.projects.v1':
        jsonEncode(projects.map((p) => p.toJson()).toList()),
    'checklist.theme.v1': theme,
    'checklist.calendarEntries.v1':
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    if (view != null) 'checklist.calendarView.v1': view,
    if (colours != null)
      'checklist.themeColours.v1': jsonEncode({theme: colours}),
    'checklist.language.v1': language,
    'checklist.welcome.v1': true,
    'checklist.lastSeenVersion.v1': checklistRelease,
  });
  if (initialDate != null) {
    await LocalStore().saveCalendarPosition(initialDate, false);
  }
  tester.view.physicalSize =
      viewport ?? (mobile ? const Size(380, 760) : const Size(1000, 800));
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
  if (navigate) {
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    expect(key('calendar-workspace'), findsOneWidget);
  }
}

void main() {
  testWidgets(
      'Cyberpunk marks today yellow and confines its red wall to selection',
      (tester) async {
    await openCalendar(tester, mobile: true, theme: 'cyberpunk');
    final today = DateUtils.dateOnly(DateTime.now());
    final first = today.day == 5 ? date(6) : date(5);
    final second = today.day == 10 ? date(11) : date(10);
    final wall = key('calendar-selected-laser-wall');
    BorderSide frame(DateTime day) => (tester
            .widget<Material>(find.descendant(
                of: calendarDay(day),
                matching: find.byWidgetPredicate((widget) =>
                    widget is Material &&
                    widget.shape is BeveledRectangleBorder)))
            .shape! as OutlinedBorder)
        .side;

    expect(
        frame(today), const BorderSide(color: Color(0xFFF3ED23), width: 1.25));
    expect(wall, findsNothing);
    await tester.tap(calendarDay(first));
    await tester.pumpAndSettle();
    expect(find.descendant(of: calendarDay(first), matching: wall),
        findsOneWidget);
    expect(tester.widget<Opacity>(wall).opacity, .15);
    expect(frame(first).color, const Color(0xFFFF2349));
    expect(frame(today).color, const Color(0xFFF3ED23));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(calendarDay(second));
    await tester.pumpAndSettle();
    expect(wall, findsOneWidget);
    expect(find.descendant(of: calendarDay(second), matching: wall),
        findsOneWidget);
  });

  testWidgets(
      'week starts Monday, shows its number and keeps entries full-width',
      (tester) async {
    final monday = DateTime(2026, 12, 7);
    final tuesday = DateTime(2026, 12, 8);
    const title =
        'Bring the printed drawings, samples, and notes for the meeting';
    await openCalendar(tester,
        mobile: true,
        view: 'week',
        initialDate: DateTime(2026, 12, 13),
        entries: [
          CalendarEntry(
              id: 'long',
              title: title,
              kind: CalendarEntryKind.task,
              start: monday,
              end: tuesday),
        ]);
    final first = calendarDay(monday);
    final next = calendarDay(tuesday);
    expect(key('calendar-week-2026-12-07'), findsOneWidget);
    expect(find.textContaining('week 50 ·'), findsOneWidget);
    expect(
        find.descendant(
            of: first, matching: key('calendar-week-number-2026-12-07')),
        findsOneWidget);
    expect(tester.getSize(first).width, greaterThan(300));
    expect(tester.getTopLeft(first).dx, tester.getTopLeft(next).dx);
    expect(
        tester.getTopLeft(next).dy, greaterThan(tester.getTopLeft(first).dy));
    final entry = key('calendar-week-entry-long-2026-12-07');
    expect(
        tester
            .widget<Text>(
                find.descendant(of: entry, matching: find.text(title)))
            .maxLines,
        isNull);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(key('calendar-entry-editor'), findsOneWidget);
  });

  test('ISO week numbers follow the Thursday at both year boundaries', () {
    expect(calendarWeekStart(DateTime(2027, 1, 3)), DateTime(2026, 12, 28));
    expect(calendarWeekNumber(DateTime(2027, 1, 3)), 53);
    expect(calendarWeekNumber(DateTime(2027, 1, 4)), 1);
    expect(calendarWeekNumber(DateTime(2018, 12, 31)), 1);
    expect(calendarWeekNumber(DateTime(2026, 12, 7)), 50);
  });

  testWidgets('month starts on Monday while showing ISO weeks across New Year',
      (tester) async {
    await openCalendar(tester, mobile: true, initialDate: DateTime(2027, 1, 1));
    final sunday = calendarDay(DateTime(2027, 1, 3));
    final monday = calendarDay(DateTime(2027, 1, 4));
    final oldYear = key('calendar-week-number-2027-01-03');
    final newYear = key('calendar-week-number-2027-01-04');
    expect(tester.widget<Text>(oldYear).data, '53');
    expect(tester.widget<Text>(newYear).data, '1');
    expect(tester.getTopLeft(monday).dy,
        greaterThan(tester.getTopLeft(sunday).dy));
    expect(
        tester.getTopLeft(monday).dx, lessThan(tester.getTopLeft(sunday).dx));
    expect(
        tester.getCenter(oldYear).dx, greaterThan(tester.getCenter(sunday).dx));
  });

  testWidgets('calendar menu hides week numbers and keeps the preference',
      (tester) async {
    await openCalendar(tester, mobile: true, initialDate: DateTime(2027, 1, 4));
    final badge = key('calendar-week-number-2027-01-04');
    final toggle = key('calendar-week-numbers');
    final menu = key('calendar-view-settings');
    expect(badge, findsOneWidget);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(badge, findsNothing);
    expect(await LocalStore().loadCalendarWeekNumbers(), isFalse);

    await tester.tap(key('calendar-view-button'));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-view-week'));
    await tester.pumpAndSettle();
    expect(key('calendar-week-2027-01-04'), findsOneWidget);
    expect(badge, findsNothing);
    expect(find.textContaining('week 1 ·'), findsNothing);

    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(badge, findsOneWidget);
    expect(find.textContaining('week 1 ·'), findsOneWidget);
    expect(await LocalStore().loadCalendarWeekNumbers(), isTrue);
  });

  for (final theme in ['boi', 'pastel', 'cyberpunk']) {
    testWidgets('reminder displays themed week numbers at the left in $theme',
        (tester) async {
      await openCalendar(tester,
          theme: theme,
          navigate: false,
          firstReminder: DateTime(2027, 1, 4, 12));
      await tester.tap(key('checklist-reminder-button'));
      await tester.pumpAndSettle();
      final previous = key('reminder-week-number-2026-12-28');
      final current = key('reminder-week-number-2027-01-04');
      expect(tester.widget<Text>(previous).data, '53');
      expect(tester.widget<Text>(current).data, '1');
      final tone = Theme.of(tester.element(current)).colorScheme.primary;
      expect(tester.widget<Text>(current).style!.color, tone);
      final monday = find.bySemanticsLabel(RegExp(r'^4, '));
      expect(
          tester.getCenter(current).dx, lessThan(tester.getCenter(monday).dx));
      expect(tester.getCenter(current).dy,
          closeTo(tester.getCenter(monday).dy, 2));
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(key('reminder-week-number-2027-02-01')).data,
          '5');
      expect(previous, findsNothing);
    });
  }

  testWidgets('calendar saves a note and time and can turn its alarm off',
      (tester) async {
    final future = DateTime(DateTime.now().year + 1, 1, 12);
    await openCalendar(tester, mobile: true, initialDate: future);
    final cell = calendarDay(future);
    await tester.tap(cell);
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-add-from-day'));
    await tester.pumpAndSettle();
    await tester.enterText(key('calendar-entry-title'), 'Planning meeting');
    final note = key('calendar-entry-note');
    await tester.ensureVisible(note);
    await tester.enterText(note, 'Bring the outline.');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final alarm = key('calendar-entry-alarm');
    await tester.ensureVisible(alarm);
    expect(tester.widget<SwitchListTile>(alarm).value, isFalse);
    await tester.tap(alarm);
    await tester.pumpAndSettle();
    final picker = find.byType(TimePickerDialog);
    final chosen = tester.widget<TimePickerDialog>(picker).initialTime;
    await tester.tap(find
        .text(MaterialLocalizations.of(tester.element(picker)).okButtonLabel));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(alarm).value, isTrue);
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    final store = LocalStore();
    final saved = (await store.loadCalendarEntries()).single;
    expect(saved.note, 'Bring the outline.');
    expect(saved.minuteOfDay, chosen.hour * 60 + chosen.minute);
    expect(saved.alarmEnabled, isTrue);
    expect(find.text(saved.note), findsOneWidget);
    await tester.tap(key('calendar-scheduled-${saved.id}'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(alarm);
    await tester.tap(alarm);
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    final disabled = (await store.loadCalendarEntries()).single;
    expect(disabled.alarmEnabled, isFalse);
    expect(disabled.minuteOfDay, saved.minuteOfDay);
    expect(disabled.note, saved.note);
  });

  test(
      'calendar backups keep notes and timing and alarms share the checklist schedule',
      () {
    final day = DateTime(2027, 1, 12);
    final reminder = ChecklistProject(
        id: 'same',
        name: 'Checklist',
        createdAt: day,
        reminderAt: DateTime(2027, 1, 12, 8));
    final alarm = CalendarEntry(
        id: 'same',
        title: 'Calendar entry',
        kind: CalendarEntryKind.event,
        start: day,
        end: day.add(const Duration(days: 3)),
        minuteOfDay: 9 * 60 + 35,
        alarmEnabled: true,
        note: 'Bring the notes');
    final backup =
        CalendarBackup.decode(CalendarBackup([alarm], [reminder]).encode());
    expect(backup.entries.single.toJson(), alarm.toJson());
    final schedule = ReminderService.schedule(backup.projects, backup.entries);
    expect(schedule.map((alarm) => alarm['id']),
        ['checklist:same', 'calendar:same']);
    expect(schedule.last['timeMillis'],
        DateTime(2027, 1, 12, 9, 35).millisecondsSinceEpoch);

    final old = CalendarEntry.fromJson({
      ...alarm.toJson(),
      'minuteOfDay': null,
      'alarmEnabled': null,
      'note': null
    });
    final done = CalendarEntry(
        id: 'done',
        title: 'Done',
        kind: CalendarEntryKind.task,
        start: day,
        end: day,
        minuteOfDay: 540,
        alarmEnabled: true,
        completed: true);
    expect(old.note, isEmpty);
    expect(ReminderService.schedule([], [old, done]), isEmpty);
    expect(
        () => CalendarEntry.fromJson({...alarm.toJson(), 'minuteOfDay': 1440}),
        throwsFormatException);
  });

  testWidgets(
      'calendar previews multiple checklists and opens the selected one',
      (tester) async {
    await openCalendar(tester, mobile: true);
    final cell = calendarDay(date(5));
    expect(find.descendant(of: cell, matching: find.text('At the market')),
        findsOneWidget);
    expect(find.descendant(of: cell, matching: find.text('Library')),
        findsOneWidget);
    final reminder =
        find.descendant(of: cell, matching: key('calendar-reminder-marker'));
    final style =
        tester.widget<DecoratedBox>(reminder).decoration as BoxDecoration;
    expect(style.color, const Color(0xFFF3ED23));
    expect(style.shape, BoxShape.rectangle);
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

  testWidgets('raised add actions keep the checklist naming and date workflow',
      (tester) async {
    await openCalendar(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    final next = DateTime(date(1).year, date(1).month + 1, 2);
    await tester.tap(calendarDay(next));
    await tester.pumpAndSettle();
    expect(find.text('open it'), findsNothing);
    expect(find.text('new entry'), findsNothing);
    for (final name in ['calendar-add-from-day', 'calendar-add-checklist']) {
      final style = tester.widget<TextButton>(key(name)).style!;
      expect(style.elevation!.resolve({}), 1.5);
    }
    await tester.tap(find.text('add new checklist'));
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
    expect(
        find.descendant(
            of: calendarDay(next), matching: find.text('Garden jobs')),
        findsOneWidget);
  });

  testWidgets(
      'German calendar returns to Notes on back and to Checklist for a new entry',
      (tester) async {
    await openCalendar(tester, fromNotes: true, language: 'german');
    expect(find.text('Kalender'), findsNothing);
    final labels =
        MaterialLocalizations.of(tester.element(key('calendar-workspace')));
    expect(tester.widget<Text>(key('calendar-period')).data,
        labels.formatMonthYear(DateTime.now()));
    await tester.tap(find.byTooltip(labels.backButtonTooltip));
    await tester.pumpAndSettle();
    expect(key('notes-sidebar'), findsOneWidget);
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    await tester.tap(calendarDay(date(6)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('neue Checkliste hinzufügen'));
    await tester.pumpAndSettle();
    expect(key('create-checklist'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(key('list-sidebar'), findsOneWidget);
    expect(await LocalStore().loadProjects(), hasLength(3));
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
      final menu = key('calendar-view-settings');
      final appearance = Theme.of(tester.element(menu));
      if (theme == 'pixel') {
        final dots =
            find.descendant(of: menu, matching: key('pixel-settings-dots'));
        final dynamic painter = tester.widget<CustomPaint>(dots).painter;
        expect(painter.colour, appearance.colorScheme.primary);
      } else {
        final dots = find.descendant(
            of: menu, matching: find.byIcon(Icons.more_vert_rounded));
        expect(dots, findsOneWidget);
        if (theme == 'cyberpunk') {
          expect(tester.widget<Icon>(dots).color, const Color(0xFFFF2349));
        }
      }
      final mode = key('calendar-view-button');
      final bounds = tester.getRect(mode);
      final settingsBounds = tester.getRect(menu);
      expect(bounds.size, settingsBounds.size);
      expect(bounds.center.dy, settingsBounds.center.dy);
      ShapeDecoration frame(Finder button) => tester
          .widgetList<DecoratedBox>(
              find.ancestor(of: button, matching: find.byType(DecoratedBox)))
          .map((widget) => widget.decoration)
          .whereType<ShapeDecoration>()
          .first;
      final previous = find.byTooltip('Previous month');
      final next = find.byTooltip('Next month');
      final labels = MaterialLocalizations.of(tester.element(mode));
      final back = find.byTooltip(labels.backButtonTooltip);
      for (final button in [back, mode, menu, previous, next]) {
        expect(tester.getSize(button), const Size.square(44));
      }
      if (theme == 'pastel') {
        for (final button in [back, mode, menu, previous, next]) {
          final shell = find
              .ancestor(of: button, matching: key('calendar-control-frame'))
              .first;
          final face = find.descendant(
              of: shell, matching: key('calendar-milk-control-face'));
          final size = tester.getSize(face);
          expect(
              size.width,
              closeTo(
                  button == back || button == menu ? 44 * 2 / 3 : 44, .001));
          expect(size.height, size.width);
          expect(tester.getCenter(face), tester.getCenter(button));
        }
      } else {
        for (final button in [back, previous, next, menu]) {
          expect(frame(button), frame(mode));
        }
        if (theme == 'sv') {
          final addTheme = Theme.of(tester.element(key('calendar-add-entry')));
          final brown =
              addTheme.textButtonTheme.style!.backgroundColor!.resolve({});
          expect(brown, const Color(0xFFE5A867));
          expect(frame(mode).color, brown);
        }
        if (theme == 'pixel') {
          for (final (button, icon) in [
            (back, Icons.arrow_back_rounded),
            (mode, Icons.calendar_month_outlined),
            (previous, Icons.chevron_left),
            (next, Icons.chevron_right),
          ]) {
            final glyph = find.descendant(
                of: button, matching: key('pixel-icon-${icon.codePoint}'));
            final dynamic painter = tester.widget<CustomPaint>(glyph).painter;
            expect(painter.colour, appearance.colorScheme.primary);
            expect(painter.glow, isTrue);
          }
        }
      }
      expect(
          tester
              .widget<Icon>(find.descendant(
                  of: previous, matching: find.byIcon(Icons.chevron_left)))
              .size,
          21);

      final today = calendarDay(DateTime.now());
      expect(find.descendant(of: today, matching: key('calendar-today-badge')),
          findsOneWidget);
      expect(
          find.descendant(
              of: mode, matching: find.byIcon(Icons.calendar_month_outlined)),
          findsOneWidget);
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
  testWidgets('calendar date and reminder produce separate priority markers',
      (tester) async {
    await openCalendar(tester, mobile: true, colours: {'low': 0xFF34AA71});
    final entry = calendarDay(date(9));
    final reminder = calendarDay(date(19));
    final entryDot =
        find.descendant(of: entry, matching: key('calendar-entry-marker'));
    final reminderSquare = find.descendant(
        of: reminder, matching: key('calendar-reminder-marker'));
    final dateStyle =
        tester.widget<DecoratedBox>(entryDot).decoration as BoxDecoration;
    final alarmStyle =
        tester.widget<DecoratedBox>(reminderSquare).decoration as BoxDecoration;
    expect(dateStyle.shape, BoxShape.circle);
    expect(alarmStyle.shape, BoxShape.rectangle);
    expect(dateStyle.color, const Color(0xFF34AA71));
    expect(dateStyle.color, alarmStyle.color);
    expect(
        find.descendant(of: entry, matching: key('calendar-reminder-marker')),
        findsNothing);
    expect(
        find.descendant(of: reminder, matching: key('calendar-entry-marker')),
        findsNothing);
    await tester.tap(reminder);
    await tester.pumpAndSettle();
    expect(find.text('Service the car'), findsWidgets);
    expect(find.text('open it'), findsOneWidget);
  });

  testWidgets('year picker drills into twelve months and swipes by year',
      (tester) async {
    final now = DateTime.now();
    await openCalendar(tester, mobile: true, view: 'year');
    final cell = key('calendar-year-${now.year}');
    final gesture = key('calendar-period-gesture');
    expect(cell, findsOneWidget);
    expect(key('calendar-month-${now.year}-${now.month}'), findsNothing);
    await tester.drag(gesture, const Offset(-245, 0));
    await tester.pumpAndSettle();
    expect(key('calendar-year-${now.year + 12}'), findsOneWidget);
    await tester.drag(gesture, const Offset(245, 0));
    await tester.pumpAndSettle();
    await tester.tap(cell);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    final month = key('calendar-month-${now.year}-${now.month}');
    expect(find.descendant(of: month, matching: key('calendar-entry-marker')),
        findsWidgets);
    expect(
        find.descendant(of: month, matching: key('calendar-reminder-marker')),
        findsWidgets);
    for (var i = 1; i <= 12; i++) {
      expect(key('calendar-month-${now.year}-$i'), findsOneWidget);
    }
    await tester.drag(gesture, const Offset(-245, 0));
    await tester.pumpAndSettle();
    expect(key('calendar-month-${now.year + 1}-12'), findsOneWidget);
    await tester.drag(gesture, const Offset(245, 0));
    await tester.pumpAndSettle();
    await tester.tap(month);
    await tester.pumpAndSettle();
    expect(calendarDay(date(5)), findsOneWidget);
    expect(await LocalStore().loadCalendarView(), 'month');
  });

  testWidgets('months move with the finger and change the title at a majority',
      (tester) async {
    await openCalendar(tester, mobile: true);
    final gesture = key('calendar-period-gesture');
    String? title() => tester.widget<Text>(key('calendar-period')).data;
    final before = title();
    final today = DateTime.now();
    final here = calendarDay(date(5));
    final next = calendarDay(DateTime(today.year, today.month + 1, 5));
    final originalX = tester.getCenter(here).dx;
    final drag = await tester.startGesture(tester.getCenter(gesture));
    await drag.moveBy(const Offset(-24, 0));
    await drag.moveBy(const Offset(-115, 0));
    await tester.pump();
    expect(tester.getCenter(here).dx, lessThan(originalX - 100));
    expect(next, findsOneWidget);
    expect(title(), before);

    await drag.moveBy(const Offset(-110, 0));
    await tester.pump();
    expect(title(), isNot(before));
    final nextTitle = title();
    await drag.up();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    expect(title(), nextTitle);
    expect(next.hitTestable(), findsOneWidget);
  });

  testWidgets('calendar button selects week, month and years', (tester) async {
    await openCalendar(tester, mobile: true);
    final picker = key('calendar-view-button');
    final gesture = key('calendar-period-gesture');
    await tester.tap(picker);
    await tester.pumpAndSettle();
    expect(key('calendar-view-month'), findsOneWidget);
    expect(key('calendar-view-year'), findsOneWidget);
    expect(key('calendar-export'), findsNothing);
    await tester.tap(key('calendar-view-week'));
    await tester.pumpAndSettle();
    expect(await LocalStore().loadCalendarView(), 'week');
    String? title() => tester.widget<Text>(key('calendar-period')).data;
    final week = title();
    expect(week, contains(' – '));
    await tester.drag(gesture, const Offset(-245, 0));
    await tester.pumpAndSettle();
    expect(title(), isNot(week));
    final following = title();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    expect(title(), following);
  });

  testWidgets('six-week month fits all days on a short phone without scrolling',
      (tester) async {
    final now = DateTime.now();
    await openCalendar(tester,
        mobile: true, view: 'year', viewport: const Size(320, 500));
    await tester.tap(key('calendar-year-${now.year}'));
    await tester.pumpAndSettle();
    final month = List.generate(12, (i) => i + 1).firstWhere((month) =>
        DateTime(now.year, month).weekday -
            DateTime.monday +
            DateUtils.getDaysInMonth(now.year, month) >
        35);
    await tester.tap(key('calendar-month-${now.year}-$month'));
    await tester.pumpAndSettle();
    final end = DateUtils.getDaysInMonth(now.year, month);
    final grid = key('calendar-period-gesture');
    final scrollable = tester.widget<Scrollable>(
        find.descendant(of: grid, matching: find.byType(Scrollable)));
    expect(scrollable.axisDirection, AxisDirection.right);
    for (var i = 1; i <= end; i++) {
      final day = calendarDay(DateTime(now.year, month, i));
      expect(day.hitTestable(), findsOneWidget);
      expect(tester.getRect(day).bottom,
          lessThanOrEqualTo(tester.getRect(grid).bottom + .001));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar shortcuts centre over each filter and have no frames',
      (tester) async {
    await openCalendar(tester, mobile: true, navigate: false);
    final button = key('workspace-calendar-button');
    final finance = key('workspace-finance-button');
    final filter = key('sidebar-filter-frame');
    void check() {
      expect(
          tester
              .getRect(button)
              .expandToInclude(tester.getRect(finance))
              .center
              .dx,
          tester.getCenter(filter).dx);
      expect(tester.getCenter(button).dy, tester.getCenter(finance).dy);
      for (final shortcut in [finance, button]) {
        final icon = tester.widget<IconButton>(shortcut);
        expect(icon.style!.side!.resolve({}), BorderSide.none);
        expect(icon.style!.backgroundColor!.resolve({}), Colors.transparent);
        expect(
            icon.style!.shape!.resolve({}).runtimeType, RoundedRectangleBorder);
      }
    }

    check();
    await tester.tap(find.bySemanticsLabel('NOTES'));
    await tester.pumpAndSettle();
    check();
  });

  testWidgets('Pixel menu icons light for the life of the popup',
      (tester) async {
    await openCalendar(tester, mobile: true, theme: 'pixel', navigate: false);
    final sortIcon = key('pixel-icon-${Icons.sort_rounded.codePoint}');
    dynamic glyph(Finder finder) => tester.widget<CustomPaint>(finder).painter!;
    expect(glyph(sortIcon).active, isFalse);
    await tester.tap(key('sidebar-filter-frame'));
    await tester.pumpAndSettle();
    expect(glyph(sortIcon).active, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(glyph(sortIcon).active, isFalse);
    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();

    final view = key('calendar-view-button');
    final icon = find.descendant(
        of: view,
        matching: key('pixel-icon-${Icons.calendar_month_outlined.codePoint}'));
    expect(glyph(icon).active, isFalse);
    await tester.tap(view);
    await tester.pumpAndSettle();
    expect(glyph(icon).active, isTrue);
    await tester.tap(key('calendar-view-month'));
    await tester.pumpAndSettle();
    expect(glyph(icon).active, isFalse);
    final menu = key('calendar-view-settings');
    final dots =
        find.descendant(of: menu, matching: key('pixel-settings-dots'));
    expect(glyph(dots).active, isFalse);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(glyph(dots).active, isTrue);
    expect(key('calendar-view-week'), findsNothing);
    expect(key('calendar-export'), findsOneWidget);
    expect(key('calendar-import'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(calendarDay(date(5)));
    await tester.pumpAndSettle();
    final dropdown = key('calendar-entry-picker');
    final arrow = find.descendant(
      of: dropdown,
      matching: key('pixel-icon-${Icons.arrow_drop_down.codePoint}'),
    );
    expect(glyph(arrow).active, isFalse);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    expect(glyph(arrow).active, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(glyph(arrow).active, isFalse);
  });

  testWidgets('Blue milk jug matches the other theme icons in Cyberpunk',
      (tester) async {
    await openCalendar(tester, theme: 'cyberpunk', navigate: false);
    await tester.tap(key('settings-toggle'));
    await tester.pumpAndSettle();
    await tester.tap(key('settings-themes'));
    await tester.pumpAndSettle();
    final jug = tester.widget<CustomPaint>(key('milk-jug-icon'));
    final pencil = find.descendant(
        of: key('theme-pencil'), matching: find.byIcon(Icons.edit_outlined));
    final dynamic painter = jug.painter;
    expect(painter.colour, tester.widget<Icon>(pencil).color);
  });

  testWidgets(
      'Scribble Valley calendar dialogs share text roles and bold Task and Event',
      (tester) async {
    await openCalendar(tester,
        mobile: true, viewport: const Size(360, 600), theme: 'sv');
    await tester.tap(key('calendar-add-entry'));
    await tester.pumpAndSettle();

    final editor = key('calendar-entry-editor');
    final editorTheme = Theme.of(tester.element(editor));
    expect(editorTheme.dialogTheme.titleTextStyle!.fontSize, 28);
    expect(editorTheme.dialogTheme.contentTextStyle!.fontSize, 22);
    for (final kind in ['task', 'event']) {
      final label = find.descendant(
          of: key('calendar-kind-$kind'), matching: find.text(kind));
      final style = tester.widget<Text>(label).style!;
      expect(DefaultTextStyle.of(tester.element(label)).style.fontSize, 20);
      expect(style.fontWeight, FontWeight.w700);
    }
    for (final date in ['start', 'end']) {
      final subtitle = find.descendant(
        of: key('calendar-$date-date'),
        matching: find.byWidgetPredicate(
            (widget) => widget is Text && widget.data?.contains(',') == true),
      );
      expect(DefaultTextStyle.of(tester.element(subtitle)).style.fontSize, 18);
    }
    final input = find.descendant(
        of: key('calendar-entry-title'), matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(input).style.fontSize, 22);
    final end = key('calendar-end-date');
    await tester.ensureVisible(end);
    await tester.pumpAndSettle();
    await tester.tap(end);
    await tester.pumpAndSettle();
    final picker = find.ancestor(
        of: key('themed-picker-input'), matching: find.byType(AlertDialog));
    final day = find.descendant(of: picker, matching: find.text('12'));
    final confirm = find.descendant(of: picker, matching: find.text('OK'));
    expect(
        Theme.of(tester.element(picker)).dialogTheme.titleTextStyle!.fontSize,
        28);
    expect(tester.widget<Text>(day).style!.fontSize, 20);
    expect(DefaultTextStyle.of(tester.element(confirm)).style.fontSize, 20);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(picker, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Scribble Valley kookaburra travels facing its direction',
      (tester) async {
    await openCalendar(tester, theme: 'sv', navigate: false);
    final bird =
        find.byKey(const ValueKey('sv-kookaburra'), skipOffstage: false);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    await tester.pump(const Duration(seconds: 29));
    expect(bird, findsNothing);
    for (var i = 30; i <= 180 && bird.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(bird, findsOneWidget);
    expect(find.descendant(of: bird, matching: find.byType(Image)),
        findsOneWidget);
    final transform = tester.widget<Transform>(bird);
    final fromLeft = transform.transform.storage.first > 0;
    final firstX = tester.getCenter(bird).dx;
    await tester.pump(const Duration(seconds: 1));
    final secondX = tester.getCenter(bird).dx;
    expect(secondX, fromLeft ? greaterThan(firstX) : lessThan(firstX));

    await tester.tap(key('workspace-calendar-button'));
    await tester.pumpAndSettle();
    expect(bird, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('calendar creates a same-day task and edits its completion',
      (tester) async {
    await openCalendar(tester, mobile: true);
    final day = date(6);
    await tester.tap(calendarDay(day));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-add-from-day'));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-kind-task'));
    await tester.enterText(key('calendar-entry-title'), 'Buy stamps');
    await tester.pump();
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    final added = (await LocalStore().loadCalendarEntries()).single;
    expect(added.start, day);
    expect(added.end, day);
    expect(added.kind, CalendarEntryKind.task);
    final item = key('calendar-scheduled-${added.id}');
    expect(item, findsOneWidget);
    await tester.tap(item);
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('calendar-complete-task'));
    await tester.tap(key('calendar-complete-task'));
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    expect((await LocalStore().loadCalendarEntries()).single.completed, isTrue);
    await tester.tap(item);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: key('calendar-entry-editor'), matching: find.text('delete')));
    await tester.pumpAndSettle();
    expect(await LocalStore().loadCalendarEntries(), isEmpty);
    expect(item, findsNothing);
  });

  testWidgets('multi-day event is visible on both dates and in the full backup',
      (tester) async {
    await openCalendar(tester, mobile: true);
    await tester.tap(calendarDay(date(10)));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-add-from-day'));
    await tester.pumpAndSettle();
    await tester.enterText(key('calendar-entry-title'), 'Garden show');
    await tester.tap(key('calendar-end-date'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(DatePickerDialog), matching: find.text('12')));
    await tester.tap(find.descendant(
        of: find.byType(DatePickerDialog), matching: find.text('OK')));
    await tester.pumpAndSettle();
    expect(find.text('same day'), findsOneWidget);
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    Finder eventOn(int day) => find.descendant(
        of: calendarDay(date(day)), matching: key('calendar-event-marker'));
    expect(eventOn(10), findsOneWidget);
    expect(eventOn(12), findsOneWidget);
    expect(eventOn(13), findsNothing);

    final store = LocalStore();
    final backup = store.decodeBackup(await store.createBackupBytes());
    final event = backup.calendarEntries.single;
    expect(event.title, 'Garden show');
    expect(event.start, date(10));
    expect(event.end, date(12));
    await store.saveCalendarEntries([]);
    await store.restoreBackup(backup);
    expect((await store.loadCalendarEntries()).single.end, date(12));
  });

  testWidgets('calendar renders four titled, coloured range lanes across days',
      (tester) async {
    final today = DateTime.now();
    final calendarOffset =
        DateTime(today.year, today.month).weekday - DateTime.monday;
    final first = date(1 + (7 - calendarOffset) % 7 + 7);
    final last = DateUtils.addDaysToDate(first, 3);
    const swatch = Color(0xFF0589C3);
    await openCalendar(tester, mobile: true, entries: [
      for (var i = 0; i < 5; i++)
        CalendarEntry(
          id: 'range-$i',
          title: 'Range $i',
          kind: CalendarEntryKind.event,
          start: first,
          end: last,
          colour: swatch.toARGB32(),
        ),
    ]);
    Rect? prior;
    for (var i = 0; i < 4; i++) {
      final band = key('calendar-range-range-$i-${calendarDateText(first)}');
      final box = tester.getRect(band);
      expect(
          box.left, closeTo(tester.getRect(calendarDay(first)).left + 3, .1));
      expect(
          box.right, closeTo(tester.getRect(calendarDay(last)).right - 3, .1));
      if (prior != null) expect(box.top, greaterThan(prior.bottom));
      prior = box;
      final surface =
          find.descendant(of: band, matching: find.byType(Material));
      expect(tester.widget<Material>(surface).color, swatch);
      expect(find.descendant(of: band, matching: find.text('Range $i')),
          findsOneWidget);
    }
    expect(
        key('calendar-range-range-4-${calendarDateText(first)}'), findsNothing);
    await tester.tap(key('calendar-range-range-0-${calendarDateText(first)}'));
    await tester.pumpAndSettle();
    expect(key('calendar-entry-editor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar theme and custom slots apply and persist ARGB colours',
      (tester) async {
    await openCalendar(tester, mobile: true, theme: 'pixel');
    await tester.tap(calendarDay(date(6)));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-add-from-day'));
    await tester.pumpAndSettle();
    await tester.enterText(key('calendar-entry-title'), 'Colour test');
    await tester.ensureVisible(key('calendar-entry-colour'));
    await tester.tap(key('calendar-entry-colour'));
    await tester.pumpAndSettle();
    final chooser = key('calendar-colour-dialog');
    for (var i = 0; i < 6; i++) {
      expect(key('calendar-theme-colour-$i'), findsOneWidget);
      final custom = key('calendar-custom-colour-$i');
      expect(
          find.descendant(of: custom, matching: find.byIcon(Icons.add_rounded)),
          findsOneWidget);
    }
    await tester.tap(key('calendar-theme-colour-2'));
    await tester.pump();
    await tester.tap(key('calendar-custom-colour-0'));
    await tester.pumpAndSettle();
    final hue = key('calendar-hsv-hue');
    expect(hue, findsOneWidget);
    expect(key('calendar-hsv-saturation'), findsOneWidget);
    expect(key('calendar-hsv-value'), findsOneWidget);
    await tester.tapAt(tester.getRect(hue).center);
    await tester.pumpAndSettle();
    final save = find.descendant(of: chooser, matching: find.text('save'));
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-save-entry'));
    await tester.pumpAndSettle();
    final store = LocalStore();
    final saved = (await store.loadCalendarEntries()).single;
    expect(saved.colour, isNotNull);
    expect((await store.loadCalendarPalette()).first, saved.colour);
    expect(CalendarEntry.fromJson(saved.toJson()).colour, saved.colour);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pixel also uses pixel graphics in the date picker',
      (tester) async {
    await openCalendar(tester, mobile: true, theme: 'pixel');
    await tester.tap(key('calendar-add-entry'));
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-end-date'));
    await tester.pumpAndSettle();
    final arrow = key('themed-picker-month-1');
    final glyph = key('pixel-icon-${Icons.chevron_right.codePoint}');
    expect(find.descendant(of: arrow, matching: glyph), findsOneWidget);
    final month = key('themed-picker-years');
    expect(
        find.descendant(
            of: month,
            matching: key('pixel-icon-${Icons.arrow_drop_down.codePoint}')),
        findsOneWidget);
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  for (final theme in ['boi', 'pixel', 'cyberpunk']) {
    testWidgets(
        'calendar palette animates and respects reduced motion in $theme',
        (tester) async {
      await openCalendar(tester, mobile: true, theme: theme);
      await tester.tap(key('calendar-add-entry'));
      await tester.pumpAndSettle();
      final rainbow = key('calendar-palette-rainbow');
      final animation = tester.widget<AnimatedBuilder>(rainbow).animation
          as Animation<double>;
      expect(find.descendant(of: rainbow, matching: find.byType(ShaderMask)),
          findsOneWidget);
      expect(key('calendar-palette-glow'),
          theme == 'boi' ? findsNothing : findsOneWidget);
      expect(animation.value, 0);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(animation.value, greaterThan(0));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pumpAndSettle();
      expect(animation.value, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('calendar settings export and merge a local calendar file',
      (tester) async {
    final exported = CalendarBackup([
      CalendarEntry(
          id: 'event',
          title: 'Study group',
          kind: CalendarEntryKind.event,
          start: date(13),
          end: date(14)),
    ], [
      ChecklistProject(
          id: 'imported-checklist',
          name: 'Trip',
          createdAt: date(13),
          calendarDate: date(13),
          coverImagePath: '/private/image.png',
          tasks: [
            ChecklistTask(
                id: 'task', text: 'Pack', linkedNoteId: 'private-note'),
          ]),
    ]);
    final platform = FilePickerPlatform.instance;
    final picker = _CalendarPicker(exported.encode());
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = platform);
    await openCalendar(tester, mobile: true);
    final menu = key('calendar-view-settings');
    final store = LocalStore();
    for (var i = 0; i < 2; i++) {
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(key('calendar-import'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('import'));
      await tester.pumpAndSettle();
    }
    expect((await store.loadCalendarEntries()).single.title, 'Study group');
    expect(await store.loadProjects(), hasLength(4));
    final imported = (await store.loadProjects()).last;
    expect(imported.coverImagePath, isNull);
    expect(imported.tasks.single.linkedNoteId, isNull);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(key('calendar-export'));
    await tester.pumpAndSettle();
    final backup = CalendarBackup.decode(picker.saved!);
    expect(backup.entries.single.end, date(14));
    expect(backup.projects, hasLength(4));
    expect(backup.projects.first.reminderDay, date(5));
  });

  test('calendar file rejects an invalid or reversed date', () {
    final entry = CalendarEntry(
        id: 'event',
        title: 'Event',
        kind: CalendarEntryKind.event,
        start: date(13),
        end: date(14));
    expect(
        () => CalendarEntry.fromJson({...entry.toJson(), 'end': '2026-02-31'}),
        throwsFormatException);
    expect(
        () => CalendarEntry.fromJson({...entry.toJson(), 'end': '1900-01-01'}),
        throwsFormatException);
  });

  test('changing a reminder leaves the independent calendar date intact', () {
    final project = ChecklistProject(
        id: 'a', name: 'A', createdAt: date(1), calendarDate: date(2));
    project.reminderAt = date(8).toUtc();
    expect(project.calendarDay, date(2));
    expect(project.reminderDay, date(8));
    final restored = ChecklistProject.fromJson(project.toJson());
    expect(restored.calendarDay, date(2));
    expect(restored.reminderDay, date(8));
    project.reminderAt = null;
    expect(project.calendarDay, date(2));
    expect(project.reminderDay, isNull);
    expect(
        ChecklistProject.fromJson(
                {'id': 'old', 'name': 'Old', 'createdAt': '2026-01-01'})
            .calendarDay,
        isNull);
  });
}

class _CalendarPicker extends FilePickerPlatform {
  _CalendarPicker(this.contents);

  final Uint8List contents;
  Uint8List? saved;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async =>
      _CalendarFile(contents);

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = bytes;
    return Uri.file('/checklist-calendar.json');
  }
}

base class _CalendarFile extends PlatformFile {
  _CalendarFile(this.bytes);

  final Uint8List bytes;

  @override
  String get name => 'checklist-calendar.json';

  @override
  Uri get uri => Uri.file('/checklist-calendar.json');

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int lengthSync() => bytes.length;

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
}
