import 'dart:typed_data' show ByteData;
import 'dart:ui' as ui;

import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

Future<void> _openApp(WidgetTester tester, String theme,
    {bool notes = false}) async {
  SharedPreferences.setMockInitialValues({
    'checklist.welcome.v1': true,
    'checklist.lastSeenVersion.v1': checklistRelease,
    'checklist.theme.v1': theme,
    if (notes) ...{
      'checklist.notes.v1':
          '[{"id":"note","name":"Test note","createdAt":"2026-11-25T11:00:00","content":""}]',
      'checklist.noteCategories.v1':
          '[{"id":"tools","name":"Workshop","colorValue":4293922083}]',
    },
  });
  tester.view.physicalSize = const Size(400, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const RepaintBoundary(
    key: ValueKey('app-pixels'),
    child: ChecklistApp(),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('open menu'));
  await tester.pumpAndSettle();
}

Rect _frameBounds(WidgetTester tester) {
  final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
  return dialog.shape!
      .getOuterPath(const Rect.fromLTWH(0, 0, 400, 200))
      .getBounds();
}

double _contentOpacity(WidgetTester tester) {
  final fade = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(FadeTransition),
  );
  return tester.widget<FadeTransition>(fade.first).opacity.value;
}

Future<ByteData> _pixels(WidgetTester tester, Finder target) async {
  final render = tester.renderObject<RenderRepaintBoundary>(target);
  return (await tester.runAsync(() async {
    final image = await render.toImage();
    try {
      return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    } finally {
      image.dispose();
    }
  }))!;
}

void main() {
  testWidgets('Cyberpunk popup expands from a rail before fading in content',
      (tester) async {
    await _openApp(tester, 'cyberpunk');
    await tester.tap(_key('sidebar-create-button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 36));

    final rail = _frameBounds(tester);
    expect(rail.width, inExclusiveRange(0, 400));
    expect(rail.height, 3);
    expect(rail.center.dx, closeTo(200, .001));
    expect(rail.center.dy, closeTo(100, .001));
    expect(_contentOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 56));
    expect(_frameBounds(tester).width, 400);
    expect(_frameBounds(tester).height, inExclusiveRange(3, 200));
    expect(_contentOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 94));
    expect(_frameBounds(tester).size, const Size(400, 200));
    expect(_contentOpacity(tester), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 94));
    expect(_contentOpacity(tester), 1);
    await tester.tap(find.text('cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Cyberpunk dialogs and menus skip motion with reduced motion',
      (tester) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await _openApp(tester, 'cyberpunk');
    final menu = tester.widget<PopupMenuButton<ProjectSort>>(
      find.byWidgetPredicate(
          (widget) => widget is PopupMenuButton<ProjectSort>),
    );
    expect(menu.popUpAnimationStyle, AnimationStyle.noAnimation);
    await tester.tap(_key('sidebar-create-button'));
    await tester.pump();
    expect(_frameBounds(tester).size, const Size(400, 200));
    expect(_contentOpacity(tester), 1);
  });

  testWidgets(
      'Cyberpunk refreshes fine TV noise and sweeps a faint horizontal band',
      (tester) async {
    await _openApp(tester, 'cyberpunk');
    final finish = _key('cyberpunk-surface-finish');
    expect(finish, findsNWidgets(2));
    final surface = find.descendant(
      of: _key('workspace-surface'),
      matching: finish,
    );
    final first = await _pixels(tester, surface);
    final width = tester.getSize(surface).width.round();
    int alpha(int x, int y) => first.getUint8((y * width + x) * 4 + 3);
    int rowAlpha(int y) =>
        List.generate(width, (x) => alpha(x, y)).reduce((a, b) => a + b);
    expect(rowAlpha(12), greaterThan(rowAlpha(150)));
    final grain = find.descendant(
      of: _key('workspace-surface'),
      matching: _key('cyberpunk-background-grain'),
    );
    final initial = await _pixels(tester, grain);
    final sidebarGrain = find.descendant(
      of: find.byType(Drawer),
      matching: _key('cyberpunk-background-grain'),
    );
    final sidebarInitial = await _pixels(tester, sidebarGrain);
    double difference(ByteData other) {
      var total = 0;
      for (var i = 3; i < initial.lengthInBytes; i += 4) {
        total += (initial.getUint8(i) - other.getUint8(i)).abs();
      }
      return total * 4 / initial.lengthInBytes;
    }

    await tester.pump(const Duration(milliseconds: 40));
    final near = difference(await _pixels(tester, grain));
    await tester.pump(const Duration(milliseconds: 720));
    final later = difference(await _pixels(tester, grain));
    expect(near, inExclusiveRange(0, 4));
    expect(later, inExclusiveRange(0, 4));
    expect((await _pixels(tester, sidebarGrain)).buffer.asUint8List(),
        orderedEquals(sidebarInitial.buffer.asUint8List()));
    expect((await _pixels(tester, surface)).buffer.asUint8List(),
        orderedEquals(first.buffer.asUint8List()));

    final layer = tester.widget<RepaintBoundary>(grain).child! as CustomPaint;
    final dynamic noise = layer.painter!;
    final int tick = noise.frame.value;
    await tester.pump(Duration(milliseconds: ((70 - tick) % 1440) * 40));
    final sweep = await _pixels(tester, grain);
    final size = tester.getSize(grain);
    final centre = size.height ~/ 2;
    int bandAlpha(int y) =>
        List.generate(width, (x) => sweep.getUint8((y * width + x) * 4 + 3))
            .reduce((a, b) => a + b);
    expect(bandAlpha(centre), greaterThan(bandAlpha(centre - 12)));

    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();
    final still = await _pixels(tester, grain);
    await tester.pump(const Duration(seconds: 2));
    expect((await _pixels(tester, grain)).buffer.asUint8List(),
        orderedEquals(still.buffer.asUint8List()));
  });

  testWidgets(
      'Cyberpunk Notes icons glitch and settle to red with the focused glow',
      (tester) async {
    await _openApp(tester, 'cyberpunk', notes: true);
    await tester.tap(find.bySemanticsLabel('NOTES'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(380, 320));
    await tester.pumpAndSettle();
    final field = _key('note-content-field');
    final dynamic initial = tester
        .widget<CustomPaint>(_key('cyberpunk-note-focus'))
        .foregroundPainter;
    expect(initial.strength, 0);
    await tester.tap(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    dynamic painter() => tester
        .widget<CustomPaint>(_key('cyberpunk-note-focus'))
        .foregroundPainter;
    expect(painter().strength, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(painter().strength, 1);
    expect(painter().focusColour, const Color(0xFFF3ED23));
    final grain = find.descendant(
      of: _key('cyberpunk-note-focus'),
      matching: _key('cyberpunk-panel-grain'),
    );
    final first = await _pixels(tester, grain);
    await tester.pump(const Duration(milliseconds: 120));
    expect((await _pixels(tester, grain)).buffer.asUint8List(),
        isNot(orderedEquals(first.buffer.asUint8List())));

    for (final format in ['bold', 'italic', 'underline']) {
      final button = _key('note-format-$format');
      final glyph =
          find.descendant(of: button, matching: _key('cyberpunk-icon-glitch'));
      Color? ink() => tester
          .widget<RichText>(
              find.descendant(of: glyph, matching: find.byType(RichText)).last)
          .text
          .style
          ?.color;
      expect(ink(), const Color(0xFFFF2349));
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(ink(), isNot(const Color(0xFFFF2349)));
      expect(ink(), isNot(const Color(0xFFF3ED23)));
      await tester.pumpAndSettle();
      expect(ink(), const Color(0xFFFF2349));
      expect(tester.widget<IconButton>(button).isSelected, isTrue);
    }
    final node = tester.widget<TextField>(field).focusNode!;
    expect(node.hasFocus, isTrue);
    node.unfocus();
    await tester.pumpAndSettle();
    expect(painter().strength, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
      'Cyberpunk category HUD keeps Remove centred and New on the right',
      (tester) async {
    await _openApp(tester, 'cyberpunk', notes: true);
    await tester.tap(find.bySemanticsLabel('NOTES'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(380, 320));
    await tester.pumpAndSettle();
    await tester.tap(_key('note-category-header-button'));
    await tester.pumpAndSettle();
    final popup = _key('category-picker-dialog');
    final shape = tester.widget<AlertDialog>(popup).shape! as OutlinedBorder;
    expect(shape.side.color, const Color(0xFFF3ED23));
    final frame = tester.getRect(popup);
    final app = _key('app-pixels');
    final width = tester.getSize(app).width.round();
    final before = await _pixels(tester, app);
    await tester.pump(const Duration(milliseconds: 120));
    final after = await _pixels(tester, app);
    final center = frame.center;
    final start = (center.dy.round() * width + center.dx.round()) * 4;
    const sampleSize = 32 * 4;
    expect(
      after.buffer.asUint8List(start, sampleSize),
      isNot(orderedEquals(before.buffer.asUint8List(start, sampleSize))),
    );
    final cancel = _key('category-cancel-button');
    final remove = _key('category-remove-button');
    final add = _key('category-new-button');
    expect(tester.getCenter(cancel).dx, lessThan(tester.getCenter(remove).dx));
    expect(tester.getCenter(remove).dx, lessThan(tester.getCenter(add).dx));
    final newShape = tester.widget<FilledButton>(add).style!.shape!.resolve({});
    expect(newShape, isA<BeveledRectangleBorder>());
    expect(
        tester.widget<FilledButton>(remove).style!.shape?.resolve({}), isNull);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.text('Workshop'), findsOneWidget);
    expect(find.text('REMOVE CATEGORY'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Cyberpunk task field glows blue while focused', (tester) async {
    await _openApp(tester, 'cyberpunk');
    await tester.tapAt(const Offset(380, 320));
    await tester.pumpAndSettle();
    final composer = find.byType(TextField);
    final field = tester.widget<TextField>(composer);
    final paint =
        find.ancestor(of: composer, matching: find.byType(CustomPaint));
    final border = tester.widget<CustomPaint>(paint.first).foregroundPainter!;
    expect(field.decoration!.focusedBorder!.borderSide.color,
        const Color(0xFF379BFF));
    expect(field.decoration!.focusedBorder!.borderSide.width,
        greaterThan(field.decoration!.enabledBorder!.borderSide.width));

    Future<int> intensity() async => (await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          const size = Size(120, 48);
          border.paint(Canvas(recorder), size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(120, 48);
          picture.dispose();
          try {
            final data = (await image.toByteData())!;
            return data.getUint8((24 * 120 + 2) * 4 + 3);
          } finally {
            image.dispose();
          }
        }))!;

    final idle = await intensity();
    await tester.tap(composer);
    await tester.pump();
    expect(field.focusNode!.hasFocus, isTrue);
    expect(await intensity(), greaterThan(idle * 2));
    field.focusNode!.unfocus();
    await tester.pump();
    expect(await intensity(), idle);
  });

  testWidgets('Cyberpunk reminder opens in red and flashes the selected date',
      (tester) async {
    await _openApp(tester, 'cyberpunk');
    await tester.tapAt(const Offset(380, 320));
    await tester.pumpAndSettle();
    await tester.tap(_key('checklist-reminder-button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 36));
    expect(_frameBounds(tester).height, 3);
    expect(_contentOpacity(tester), 0);
    await tester.pumpAndSettle();
    const red = Color(0xFFFF2349);
    final dialog =
        tester.widget<AlertDialog>(_key('checklist-reminder-dialog'));
    final frame = dialog.shape! as OutlinedBorder;
    expect(frame.side.color, red);
    const panel = Rect.fromLTWH(0, 0, 400, 200);
    expect(frame.getOuterPath(panel).contains(const Offset(398, 198)), isFalse);

    final calendar = _key('checklist-reminder-calendar');
    const selected = {WidgetState.selected};
    DatePickerThemeData style() => DatePickerTheme.of(tester.element(calendar));
    final day = style().dayShape!.resolve(selected)!;
    expect(day.side.color.toARGB32(), red.toARGB32());
    expect(day.side.width, lessThan(1));
    final square = day.getOuterPath(const Rect.fromLTWH(0, 0, 38, 44));
    expect(square.getBounds().height, square.getBounds().width);
    expect(square.contains(const Offset(37, 40)), isFalse);
    final idle = style().dayBackgroundColor!.resolve(selected)!;

    await tester.tap(find.descendant(of: calendar, matching: find.text('15')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 86));
    final flash = style().dayBackgroundColor!.resolve(selected)!;
    expect(flash.g, greaterThan(.8));
    expect(flash.a, greaterThan(idle.a));
    await tester.pumpAndSettle();
    expect(style().dayBackgroundColor!.resolve(selected), idle);
    expect(find.bySemanticsLabel(RegExp(r'^15, ')), findsOneWidget);
  });

  testWidgets('Boi keeps its existing popup shape and visual treatment',
      (tester) async {
    await _openApp(tester, 'boi');
    expect(_key('cyberpunk-surface-finish'), findsNothing);
    final menu = tester.widget<PopupMenuButton<ProjectSort>>(
      find.byWidgetPredicate(
          (widget) => widget is PopupMenuButton<ProjectSort>),
    );
    expect(menu.popUpAnimationStyle, isNull);
    await tester.tap(_key('sidebar-create-button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 36));
    expect(_frameBounds(tester).size, const Size(400, 200));
    expect(_contentOpacity(tester), 0);
  });
}
