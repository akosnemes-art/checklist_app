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
  testWidgets('Settings opens the donation message above the Ko-fi widget',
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
    final slot = keyed('donation-widget-slot');
    expect(tester.widget<Text>(message).data,
        "Me and my partner Lydia would love to connect our lives together, but I'm living in England and she lives in Australia. The cheapest visa costs AU\$12000 and we are both poor so if you like the app please consider donating. Thank you kindly!");
    expect(
        tester.getBottomLeft(message).dy, lessThan(tester.getTopLeft(slot).dy));
    expect(tester.getSize(slot).height, greaterThan(250));
    expect(views.singleWhere((call) => call.method == 'create').arguments,
        containsPair('viewType', 'checklist/donation_widget'));

    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    await tester.pumpAndSettle();
    expect(tester.getSize(slot).height, greaterThan(250));
    expect(views.where((call) => call.method == 'create'), hasLength(1));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);

    await tester.tap(keyed('donation-browser'));
    await tester.pumpAndSettle();
    expect(launched.single.arguments,
        containsPair('url', 'https://ko-fi.com/akosnemes'));
    await tester.tap(keyed('donation-close'));
    await tester.pumpAndSettle();
    expect(keyed('donation-dialog'), findsNothing);
    expect(keyed('settings-donate'), findsOneWidget);
    expect(views.map((call) => call.method), contains('dispose'));
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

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
