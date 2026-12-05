import 'dart:convert';
import 'dart:io';

import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Donate centres the framed logo above the website and email',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
    });
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final messenger = tester.binding.defaultBinaryMessenger;
    final views = <MethodCall>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform_views,
        (call) async {
      views.add(call);
      return switch (call.method) {
        'create' => 1,
        'resize' => {
            'width': call.arguments['width'],
            'height': call.arguments['height'],
          },
        _ => null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          null,
        ));
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final launched = <MethodCall>[];
    messenger.setMockMethodCallHandler(launcher, (call) async {
      launched.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));

    Finder keyed(String key) => find.byKey(ValueKey(key));
    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(keyed('settings-toggle'));
    await tester.pumpAndSettle();
    expect(views, isEmpty);
    await tester.tap(keyed('settings-donate'));
    await tester.pumpAndSettle();

    final message = keyed('donation-message');
    final pageFrame = keyed('donation-page-frame');
    final logoFrame = keyed('donation-logo-frame');
    final logo = keyed('donation-logo');
    final browser = keyed('donation-browser');
    final email = keyed('donation-email');
    final slot = keyed('donation-widget-slot');
    expect(tester.widget<Text>(message).data,
        'Hi. Its Akos and Lydia here. We are a couple and currently living far apart. Akos in England and Lydia is in Australia. For our love to be together we have a final problem to tackle which is the partnership visa costs. We are not high earners and we are looking for ways to seek founds and this is why we are here sharing our talent with you as a well deserved thank you for your support!\n💕');
    expect(tester.getCenter(logo).dx, tester.getCenter(pageFrame).dx);
    expect(tester.getRect(logoFrame).contains(tester.getTopLeft(logo)), isTrue);
    expect(tester.getTopLeft(message).dy, lessThan(tester.getTopLeft(logo).dy));
    double gapAfter(Finder above, Finder below) =>
        tester.getTopLeft(below).dy - tester.getBottomLeft(above).dy;
    final phoneGap = gapAfter(logoFrame, browser);
    expect(phoneGap, greaterThan(12));
    expect(gapAfter(browser, email), greaterThan(8));
    expect(gapAfter(email, slot), greaterThan(12));
    expect(tester.getSize(slot).height, greaterThan(160));
    expect(views.singleWhere((call) => call.method == 'create').arguments,
        containsPair('viewType', 'checklist/donation_widget'));

    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpAndSettle();
    expect(gapAfter(logoFrame, browser), greaterThan(phoneGap));
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    await tester.pumpAndSettle();
    expect(tester.getSize(slot).height, greaterThan(250));
    expect(views.where((call) => call.method == 'create'), hasLength(1));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);

    await tester.tap(browser);
    await tester.pumpAndSettle();
    await tester.tap(email);
    await tester.pumpAndSettle();
    expect(launched.map((call) => call.arguments['url']), [
      'https://ko-fi.com/akosnemes',
      'mailto:akosnemes@proton.me',
    ]);
    await tester.tap(keyed('donation-close'));
    await tester.pumpAndSettle();
    expect(keyed('donation-dialog'), findsNothing);
    expect(keyed('settings-donate'), findsOneWidget);
    expect(views.map((call) => call.method), contains('dispose'));
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('Scribble Valley uses wood frames and its dialog type scale',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
      'checklist.theme.v1': 'sv',
    });
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-donate')));
    await tester.pumpAndSettle();

    for (final key in [
      'donation-page-frame',
      'donation-logo-frame',
      'donation-message-frame',
    ]) {
      final frame = tester.widget<DecoratedBox>(find.byKey(ValueKey(key)));
      final decoration = frame.decoration as ShapeDecoration;
      expect((decoration.shape as RoundedRectangleBorder).side,
          const BorderSide(color: Color(0xFF764330), width: 2));
    }
    expect(find.byKey(const ValueKey('donation-hanger')), findsOneWidget);
    final message =
        tester.widget<Text>(find.byKey(const ValueKey('donation-message')));
    expect(message.style?.fontFamily, 'VT323');
    expect(message.style?.fontSize, 22);
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));

  test('the donation page restricts its widget to secure origins', () {
    final html = File('assets/donations/ko_fi.html').readAsStringSync();
    final options =
        RegExp(r'<script>([\s\S]+?)</script>').firstMatch(html)![1]!;
    final hash = base64.encode(sha256.convert(utf8.encode(options)).bytes);

    expect(html, isNot(contains('http://')));
    expect(html, contains("default-src 'none'"));
    expect(html, contains("frame-src about: https://ko-fi.com;"));
    expect(html, contains("'sha256-$hash'"));
    expect(options, contains("kofiWidgetOverlay.draw('akosnemes'"));
    expect(
        options, contains("'floating-chat.donateButton.text': 'Support me'"));
    expect(options, contains("'#5bc0de'"));
    expect(options, contains("'#323842'"));
  });
}
