import 'dart:ui' as ui;

import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _load(WidgetTester tester, String theme,
    {bool mobile = false, Map<String, Object> preferences = const {}}) async {
  SharedPreferences.setMockInitialValues({
    'checklist.welcome.v1': true,
    'checklist.lastSeenVersion.v1': checklistRelease,
    'checklist.theme.v1': theme,
    'checklist.selectedProject.v1': 'first',
    'checklist.projects.v1':
        '[{"id":"first","name":"First project","createdAt":"2026-11-20T12:00:00Z",'
            '"tasks":[{"id":"check","text":"Linked task","linkedNoteId":"note","isDone":false},'
            '{"id":"other","text":"Another task","isDone":false}]},'
            '{"id":"second","name":"Second project","createdAt":"2026-11-19T12:00:00Z","tasks":[]}]',
    'checklist.notes.v1':
        '[{"id":"note","name":"Linked details","createdAt":"2026-11-11T12:00:00Z","content":"Note body"}]',
    ...preferences,
  });
  tester.view.physicalSize = Size(mobile ? 400 : 960, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ChecklistApp());
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Cyberpunk modes light both words and glitch each create action',
      (tester) async {
    await _load(tester, 'cyberpunk');
    final ghost = _key('cyberpunk-create-ghost');
    expect(ghost, findsNothing);
    for (final (label, action) in [
      ('NOTES', 'NEW NOTE'),
      ('CHECKLIST', 'NEW CHECKLIST'),
    ]) {
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(ghost, findsOneWidget);
      expect(find.text(action), findsWidgets);
      for (final caption in ['CHECKLIST', 'NOTES']) {
        final word = tester.widget<Text>(find.text(caption));
        expect(word.style?.shadows, isNotEmpty);
      }
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(ghost, findsNothing);
      for (final caption in ['CHECKLIST', 'NOTES']) {
        expect(tester.widget<Text>(find.text(caption)).style?.shadows, isNull);
      }
    }

    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    await _tap(tester, find.bySemanticsLabel('NOTES'));
    expect(ghost, findsNothing);
    expect(tester.widget<Text>(find.text('NOTES')).style?.shadows, isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Cyberpunk hologram dims and morphs from its rectangular pose',
      (tester) async {
    await _load(tester, 'cyberpunk', mobile: true);
    final fragments = _key('cyberpunk-meltdown');
    expect(
        tester
            .widget<Opacity>(
                find.descendant(of: fragments, matching: find.byType(Opacity)))
            .opacity,
        .3);
    final hologram = _key('cyberpunk-hologram');
    final dynamic painter =
        (tester.widget<RepaintBoundary>(hologram).child! as CustomPaint)
            .painter;
    expect(painter.wireframeOpacity, .5);

    final dynamic morph = painter.morph;
    final initial = morph.value;
    final size = tester.getSize(hologram);
    final List<Offset> rectangular = painter.projectCorners(size);
    await tester.pump(const Duration(seconds: 17));
    expect(morph.value, initial);
    for (var i = 0; i < 30 && morph.value == initial; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(morph.value, isNot(initial));
    expect((morph.value.from as Enum).name, 'rectangle');
    final target = (morph.value.to as Enum).name;
    expect(target, anyOf('triangle', 'cube'));
    await tester.pump(const Duration(seconds: 1));
    final List<Offset> transformed = painter.projectCorners(size);
    expect(transformed, isNot(rectangular));
    if (target == 'triangle') {
      expect(transformed[1], transformed[0]);
      expect(transformed[5], transformed[4]);
    } else {
      expect((transformed[4] - transformed[0]).distance,
          greaterThan((rectangular[4] - rectangular[0]).distance));
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
      'Cyberpunk linked note uses the same yellow glyph and timed glitch',
      (tester) async {
    await _load(tester, 'cyberpunk');
    final rowIcon = _key('task-note-icon-check');
    Finder glyph(Finder parent) => find.descendant(
        of: parent, matching: find.byIcon(Icons.sticky_note_2_rounded));
    const yellow = Color(0xFFF3ED23);
    final icon = tester.widget<Icon>(glyph(rowIcon));
    expect(icon.color, yellow);
    final builder = find.descendant(
      of: rowIcon,
      matching: find.byType(ValueListenableBuilder<int>),
    );
    final clock =
        tester.widget<ValueListenableBuilder<int>>(builder).valueListenable;
    final startedAt = tester.binding.clock.now();
    DateTime? flashedAt;
    clock.addListener(() {
      if (clock.value == 1) flashedAt ??= tester.binding.clock.now();
    });

    await tester.tap(_key('task-note-button-check'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    final popupIcon = _key('linked-note-popup-icon');
    expect(tester.widget<Icon>(glyph(popupIcon)).color, yellow);
    expect(tester.widget<Icon>(glyph(popupIcon)).size, icon.size);

    await tester.pump(const Duration(seconds: 28));
    expect(flashedAt, isNull);
    for (var i = 0; i < 94 && flashedAt == null; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(flashedAt, isNotNull);
    expect(
        flashedAt!.difference(startedAt).inSeconds, inInclusiveRange(29, 120));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
      'Pixel gives open boxes a green halo and spaces reminder controls',
      (tester) async {
    await _load(tester, 'pixel', mobile: true);
    final checkbox = _key('task-checkbox-check');
    final glow = find.descendant(
        of: checkbox, matching: _key('pixel-empty-checkbox-glow'));
    final box = tester.widget<Checkbox>(
      find.descendant(of: checkbox, matching: find.byType(Checkbox)),
    );
    expect(box.side?.color, const Color(0xFFA9FF42));
    expect(glow, findsOneWidget);
    await _tap(tester, checkbox);
    expect(glow, findsNothing);

    await _tap(tester, _key('checklist-reminder-button'));
    final arrows =
        [-1, 1].map((step) => _key('themed-picker-month-$step')).toList();
    expect(tester.getCenter(arrows[1]).dx - tester.getCenter(arrows[0]).dx, 40);
    final gap = _key('pixel-reminder-month-gap');
    expect(tester.getSize(gap).height, 10);
    expect(tester.getTopLeft(gap).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(arrows.last).dy));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Scribble Valley fits larger sidebar labels and shares menu type',
      (tester) async {
    const ink = Color(0xFF1F4F40);
    await _load(tester, 'sv', preferences: {
      'checklist.themeColours.v1': '{"sv":{"text":${ink.toARGB32()}}}',
      'checklist.notes.v1':
          '[{"id":"note","name":"Note one","createdAt":"2026-11-12T12:00:00Z","content":""},'
              '{"id":"other-note","name":"Note two","createdAt":"2026-11-11T12:00:00Z","content":""}]',
    });
    final firstRow = _key('sidebar-project-first');
    final secondRow = _key('sidebar-project-second');
    final name =
        find.descendant(of: firstRow, matching: find.text('First project'));
    expect(tester.widget<Text>(name).style?.fontSize, 18);
    final metadata = find.descendant(
        of: firstRow, matching: find.textContaining('0/2 done'));
    expect(tester.widget<Text>(metadata).style?.fontSize, 16);
    final tile = find.descendant(of: firstRow, matching: find.byType(ListTile));
    final checklistRow = tester.widget<ListTile>(tile);
    final checklistTitle = tester.widget<Text>(name).style!;
    expect(tester.widget<ListTile>(tile).visualDensity,
        const VisualDensity(vertical: -2));
    expect(tester.getTopLeft(secondRow).dy - tester.getBottomLeft(tile).dy, 2);

    void expectMenuType(String label, {Color? colour}) {
      final text = find.text(label).last;
      final effective = DefaultTextStyle.of(tester.element(text))
          .style
          .merge(tester.widget<Text>(text).style);
      expect(effective.fontFamily, 'VT323');
      expect(effective.fontSize, 20);
      expect(effective.fontWeight, FontWeight.w700);
      if (colour != null) expect(effective.color, colour);
    }

    await _tap(tester, find.byTooltip('sort checklists'));
    expectMenuType('date · newest', colour: ink);
    await tester.tapAt(const Offset(920, 680));
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Set priority'));
    expectMenuType('high');
    await tester.tapAt(const Offset(920, 680));
    await tester.pumpAndSettle();
    await _tap(tester, find.bySemanticsLabel('NOTES'));
    final noteRow = _key('sidebar-note-note');
    final noteTile =
        find.descendant(of: noteRow, matching: find.byType(ListTile));
    final note = tester.widget<ListTile>(noteTile);
    final noteTitle = (note.title as Text).style!;
    expect(noteTitle.fontSize, checklistTitle.fontSize);
    expect(noteTitle.height, checklistTitle.height);
    expect(noteTitle.fontWeight, checklistTitle.fontWeight);
    expect(note.visualDensity, checklistRow.visualDensity);
    expect(note.minVerticalPadding, checklistRow.minVerticalPadding);
    final noteMetadata = find.descendant(
      of: noteRow,
      matching: find.byWidgetPredicate(
          (widget) => widget is Text && widget.style?.fontSize == 16),
    );
    expect(tester.widget<Text>(noteMetadata).style!.height, 1);
    expect(
        tester.getTopLeft(_key('sidebar-note-other-note')).dy -
            tester.getBottomLeft(noteTile).dy,
        2);
    await _tap(tester, find.byTooltip('sort notes'));
    expectMenuType('category · a–z', colour: ink);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Scribble Valley sends stepped blue water across a brown track',
      (tester) async {
    await _load(tester, 'sv');
    Future<List<int>> pixels(Finder target, int width, int height) async {
      final painter = tester.widget<CustomPaint>(target).painter!;
      return (await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        painter.paint(
            Canvas(recorder), Size(width.toDouble(), height.toDouble()));
        final picture = recorder.endRecording();
        final image = await picture.toImage(width, height);
        picture.dispose();
        try {
          final bytes =
              (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!
                  .buffer
                  .asUint8List();
          return [
            for (var i = 0; i < bytes.length; i += 4)
              bytes[i + 3] << 24 |
                  bytes[i] << 16 |
                  bytes[i + 1] << 8 |
                  bytes[i + 2],
          ];
        } finally {
          image.dispose();
        }
      }))!;
    }

    final hills = _key('sv-landscape');
    final hillside = await pixels(hills, 380, 700);
    expect(hillside.toSet(),
        containsAll([0xFFA8BE8F, 0xFFC0CCA0, 0xFFA2BA79, 0xFFBCC887]));
    final bar = _key('scribble-liquid-progress');
    dynamic painter() => tester.widget<CustomPaint>(bar).painter;
    expect(painter().value, 0);
    expect(
        tester.renderObject(bar), paints..rect(color: const Color(0xFF764330)));

    await tester.tap(_key('task-checkbox-check'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(painter().value, inExclusiveRange(0, .5));
    const width = 300;
    final head = (width * (painter().value as double)).floor();
    expect(
        tester.renderObject(bar),
        paints
          ..rect(color: const Color(0xFF764330))
          ..clipPath()
          ..rect(color: const Color(0xFF65C8F6)));
    final water = await pixels(bar, width, 5);
    expect(water[3 * width + head - 1], 0xFFB4E9FA);
    expect(water[3 * width + head + 1], 0xFF764330);
    await tester.pumpAndSettle();
    expect(painter().value, .5);
    await _tap(tester, _key('task-checkbox-other'));
    expect(painter().value, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Copper polishes the task tick, progress and credits names',
      (tester) async {
    await _load(tester, 'goth');
    final progress = _key('copper-checklist-progress');
    dynamic painter() => tester.widget<CustomPaint>(progress).painter;
    expect(painter().value, 0);
    final checkbox = _key('task-checkbox-check');
    await tester.tap(checkbox);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(painter().value, inExclusiveRange(0, .5));
    final check =
        find.descendant(of: checkbox, matching: _key('copper-checkmark'));
    expect(tester.widget<Icon>(check).shadows, isNotEmpty);
    expect(
      find.descendant(of: checkbox, matching: _key('copper-glyph-shine')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(painter().value, .5);

    await _tap(tester, _key('settings-toggle'));
    await _tap(tester, _key('settings-about'));
    final designer = find.text('designed by Ákos Nemes');
    final version = _key('about-version');
    expect(tester.widget<Text>(version).data, 'v$checklistVersion');
    expect(tester.getTopLeft(version).dy,
        greaterThan(tester.getTopLeft(designer).dy));

    await tester.tap(_key('about-credits'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    for (final name in ['Ákos Nemes', 'Codex AI']) {
      expect(
        find.ancestor(of: find.text(name), matching: _key('copper-glyph')),
        findsOneWidget,
      );
    }
    expect(
        find.ancestor(of: find.text('design'), matching: _key('copper-glyph')),
        findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
