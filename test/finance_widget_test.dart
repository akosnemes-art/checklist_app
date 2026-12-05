import 'package:checklist_app/app_version.dart';
import 'package:checklist_app/main.dart';
import 'package:checklist_app/models/finance.dart';
import 'package:checklist_app/services/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder keyed(String name) => find.byKey(ValueKey(name));

void main() {
  test('finance amounts use exact minor units and categories ignore case', () {
    expect(parseFinanceAmount('10,05'), 1005);
    expect(parseFinanceAmount('10.5'), 1050);
    expect(parseFinanceAmount('0.009'), isNull);
    expect(parseFinanceAmount('-10'), isNull);
    expect(parseFinanceAmount('0'), isNull);
    final dec = DateTime(2026, 12, 3);
    final ledger = FinanceLedger(currency: 'GBP', transactions: [
      FinanceTransaction(
          id: '1',
          kind: FinanceKind.expense,
          date: dec,
          amount: 1005,
          category: 'Food',
          note: ''),
      FinanceTransaction(
          id: '2',
          kind: FinanceKind.expense,
          date: dec,
          amount: 100,
          category: 'food',
          note: ''),
      FinanceTransaction(
          id: '3',
          kind: FinanceKind.income,
          date: dec,
          amount: 5000,
          category: 'Salary',
          note: ''),
      FinanceTransaction(
          id: '4',
          kind: FinanceKind.expense,
          date: DateTime(2026, 11),
          amount: 999,
          category: 'Food',
          note: ''),
    ]);
    final roundTrip = FinanceLedger.fromJson(ledger.toJson());
    final summary = FinanceMonthSummary(roundTrip, dec);
    expect(summary.spentOn('FOOD'), 1105);
    expect(summary.balance, 3895);
    expect(summary.transactions.length, 3);
    expect(FinanceMonthSummary(roundTrip, DateTime(2026, 11)).balance, -999);
  });

  test(
      'legacy records migrate to cash and transfers only move account balances',
      () {
    final day = DateTime(2026, 12, 3);
    final legacy = FinanceLedger.fromJson({
      'currency': 'GBP',
      'budgets': [],
      'transactions': [
        {
          'id': 'before',
          'date': '2026-12-03',
          'kind': 'income',
          'amount': 100000,
          'category': 'Salary',
          'note': ''
        },
      ],
    });
    final updated = legacy.copyWith(transactions: [
      ...legacy.transactions,
      FinanceTransaction(
          id: 'transfer',
          kind: FinanceKind.transfer,
          date: day,
          amount: 12505,
          category: '',
          note: 'Deposit',
          account: 'cash',
          destination: 'bank',
          minute: 480,
          tags: ['savings'],
          favourite: true),
      FinanceTransaction(
          id: 'card',
          kind: FinanceKind.expense,
          date: day,
          amount: 1500,
          category: 'Food',
          note: '',
          account: 'card'),
    ]);
    final roundTrip = FinanceLedger.fromJson(updated.toJson());
    expect(roundTrip.transactions.first.account, 'cash');
    final summary = FinanceMonthSummary(roundTrip, day);
    expect((summary.income, summary.expenses, summary.balance),
        (100000, 1500, 98500));
    expect(roundTrip.accounts.map(roundTrip.accountBalance),
        [87495, 12505, -1500]);
    expect(roundTrip.transactions[1].tags, ['savings']);
    expect(roundTrip.netBefore(day.add(const Duration(days: 1))), 98500);
  });

  test('installments retain cents and month-end repeat anchors', () {
    final original = FinanceTransaction(
        id: 'rent',
        kind: FinanceKind.expense,
        date: DateTime(2027, 1, 31),
        amount: 1001,
        category: 'Rent',
        note: '');
    final entries = financeSchedule(original, FinanceSchedule.instalments, 3);
    expect(entries.map((item) => item.date.day), [31, 28, 31]);
    expect(entries.map((item) => item.amount), [334, 334, 333]);
    expect(entries.map((item) => item.id).toSet().length, 3);
    expect(
        financeSchedule(original, FinanceSchedule.monthly, 3)
            .map((item) => item.amount),
        [1001, 1001, 1001]);
  });

  testWidgets(
      'finance shortcut tracks transactions, budgets and charts offline',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
    });
    final store = LocalStore();
    await store.saveFinance(const FinanceLedger(currency: 'GBP'));
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openFinance() async {
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      final finance = keyed('workspace-finance-button');
      expect(tester.getCenter(finance).dx,
          lessThan(tester.getCenter(keyed('workspace-calendar-button')).dx));
      await tap(finance);
      expect(keyed('finance-workspace'), findsOneWidget);
    }

    Future<void> add(String amount, String category,
        {bool income = false}) async {
      await tap(keyed('finance-add-transaction'));
      if (income) await tap(keyed('finance-kind-income'));
      await tester.enterText(keyed('finance-amount'), amount);
      await tester.enterText(keyed('finance-category'), category);
      await tap(keyed('finance-save'));
    }

    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    await openFinance();
    expect(keyed('finance-tab-transactions'), findsOneWidget);
    expect(keyed('finance-tab-settings'), findsOneWidget);
    expect(
        tester
            .widget<FloatingActionButton>(keyed('finance-add-transaction'))
            .child,
        isNotNull);
    expect(find.text('finance'), findsNothing);
    final back = keyed('finance-back');
    final transactions = keyed('finance-tab-transactions');
    expect(tester.getSize(back).width, 44);
    expect(tester.getSize(back).height, tester.getSize(transactions).height);
    expect(tester.getRect(back).right, tester.getRect(transactions).left);
    expect(tester.getSize(transactions).width, greaterThan(44));
    await add('12.75', 'Food');
    await add('100.25', 'Salary', income: true);
    expect(tester.widget<Text>(keyed('finance-total-balance')).data, '£87.50');

    await tap(keyed('finance-period-total'));
    await tap(keyed('finance-set-budget'));
    await tap(keyed('finance-budget-overall'));
    await tester.enterText(keyed('finance-category'), 'food');
    await tester.enterText(keyed('finance-amount'), '10.00');
    await tap(keyed('finance-save'));
    expect(find.text('£2.75 over budget'), findsOneWidget);

    await tap(keyed('finance-tab-stats'));
    final selector = keyed('finance-pie-selector');
    final panel = tester.getRect(keyed('finance-pie-panel'));
    final income = keyed('finance-pie-income');
    final expenses = keyed('finance-pie-expenses');
    expect(tester.getTopLeft(selector), panel.topLeft);
    expect(tester.getSize(selector).width, panel.width);
    expect(tester.getRect(selector),
        tester.getRect(income).expandToInclude(tester.getRect(expenses)));
    expect(tester.getSize(income).width, tester.getSize(expenses).width);
    await tap(income);
    expect(find.text('income by category'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);
    await tap(expenses);
    expect(find.text('spending by category'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(keyed('finance-pie-chart'), findsOneWidget);
    await tap(keyed('finance-previous-month'));
    expect(find.text('No expenses this month.'), findsOneWidget);
    await tap(keyed('finance-next-month'));
    expect(keyed('finance-pie-chart'), findsOneWidget);
    await tap(keyed('finance-stats-period'));
    await tap(find.text('yearly').last);
    final peak = keyed('finance-peak-${DateTime.now().month}');
    expect(peak, findsOneWidget);
    expect(find.text('balance trend'), findsOneWidget);
    expect((await store.loadFinance())!.transactions.length, 2);

    final backup = store.decodeBackup(await store.createBackupBytes());
    expect(backup.finance!.budgets.single.limit, 1000);
    await store.saveFinance(const FinanceLedger(currency: 'GBP'));
    await store.restoreBackup(backup);
    expect((await store.loadFinance())!.transactions.length, 2);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Finance settings manage an account and subcategory and the plus records a transfer',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
    });
    final store = LocalStore();
    await store.saveFinance(const FinanceLedger(currency: 'GBP'));
    tester.view.physicalSize = const Size(360, 750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tap(keyed('workspace-finance-button'));
    await tap(keyed('finance-tab-settings'));
    expect(keyed('finance-add-transaction'), findsNothing);
    await tap(keyed('finance-add-account'));
    await tester.enterText(keyed('finance-account-name'), 'Holiday cash');
    await tester.enterText(keyed('finance-account-opening'), '30');
    await tap(keyed('finance-account-save'));
    expect((await store.loadFinance())!.accounts.last.opening, 3000);
    final subcategories = keyed('finance-subcategories');
    expect(find.descendant(of: subcategories, matching: find.byType(Switch)),
        findsNothing);
    final thumb = find.descendant(
        of: subcategories, matching: find.byType(AnimatedAlign));
    expect(tester.widget<AnimatedAlign>(thumb).alignment,
        AlignmentDirectional.centerStart);
    await tap(subcategories);
    expect(tester.widget<AnimatedAlign>(thumb).alignment,
        AlignmentDirectional.centerEnd);
    expect(find.text('close finance'), findsNothing);
    await tap(keyed('finance-add-category'));
    await tester.enterText(keyed('finance-category-name'), 'Groceries');
    await tap(find.text('none'));
    await tap(find.text('food').last);
    await tap(keyed('finance-category-save'));
    expect(
        (await store.loadFinance())!.categories.last.name, 'food / Groceries');

    await tap(keyed('finance-tab-transactions'));
    await tap(keyed('finance-add-transaction'));
    await tap(keyed('finance-kind-transfer'));
    await tester.enterText(keyed('finance-amount'), '10.05');
    await tap(keyed('finance-save'));
    final ledger = (await store.loadFinance())!;
    expect(ledger.transactions.single.kind, FinanceKind.transfer);
    expect(ledger.transactions.single.destination, 'bank');
    expect(tester.widget<Text>(keyed('finance-total-balance')).data, '£0.00');
    await tap(keyed('finance-period-calendar'));
    expect(keyed('finance-calendar-day-${DateTime.now().day}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Finance swipes periods, opens new entries today and returns to Notes',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
    });
    final now = DateUtils.dateOnly(DateTime.now());
    final oldDay = DateUtils.addMonthsToMonthDate(now, -1);
    final store = LocalStore();
    await store.saveFinance(FinanceLedger(currency: 'GBP', transactions: [
      FinanceTransaction(
          id: 'old',
          kind: FinanceKind.expense,
          date: oldDay,
          amount: 1400,
          category: 'Housing',
          note: ''),
    ]));
    tester.view.physicalSize = const Size(360, 750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tap(find.bySemanticsLabel('NOTES'));
    await tap(keyed('workspace-finance-button'));

    final swipe = keyed('finance-period-swipe');
    Future<void> selectBySwipe(double direction, String label) async {
      await tester.drag(swipe, Offset(direction * 236, 0));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<Semantics>(keyed('finance-period-selection-$label'))
              .properties
              .selected,
          isTrue);
    }

    final daily = find.byKey(const PageStorageKey('finance-scroll-daily'));
    final calendar =
        find.byKey(const PageStorageKey('finance-scroll-calendar'));
    final settledLeft = tester.getTopLeft(daily).dx;
    final gesture = await tester.startGesture(tester.getCenter(swipe));
    await gesture.moveBy(const Offset(-24, 0));
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump();
    expect(tester.getTopLeft(daily).dx, lessThan(settledLeft));
    expect(calendar, findsOneWidget);
    await gesture.moveBy(const Offset(-140, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(calendar, findsOneWidget);

    for (final period in ['monthly', 'total', 'notes']) {
      await selectBySwipe(-1, period);
    }
    await selectBySwipe(-1, 'notes');
    for (final period in ['total', 'monthly', 'calendar', 'daily']) {
      await selectBySwipe(1, period);
    }

    final dateField = keyed('finance-date');
    final labels = MaterialLocalizations.of(tester.element(swipe));
    await tap(keyed('finance-previous-month'));
    await tap(keyed('finance-transaction-old'));
    expect(
        find.descendant(
            of: dateField,
            matching: find.text(labels.formatMediumDate(oldDay))),
        findsOneWidget);
    await tap(find.text('cancel'));
    await tap(keyed('finance-add-transaction'));
    expect(
        find.descendant(
            of: dateField, matching: find.text(labels.formatMediumDate(now))),
        findsOneWidget);

    final account = keyed('finance-account-input');
    final calculator = keyed('finance-calculator-button');
    final category = keyed('finance-category-dropdown');
    final controlHeight = tester.getSize(account).height;
    expect(controlHeight, closeTo(40, 0.1));
    expect(tester.getSize(calculator).height, closeTo(controlHeight, 0.1));
    expect(tester.getSize(category).height, closeTo(controlHeight, 0.1));
    final accountMenu = find.descendant(
        of: account, matching: find.byType(DropdownButton<String>));
    expect(
        tester.widget<DropdownButton<String>>(accountMenu).menuMaxHeight, 216);
    expect(
        tester.widget<PopupMenuButton<String>>(category).constraints!.maxHeight,
        216);
    await tap(keyed('finance-kind-income'));
    await tester.enterText(keyed('finance-amount'), '10.05');
    await tester.enterText(keyed('finance-category'), 'Salary');
    await tap(keyed('finance-save'));
    final saved = (await store.loadFinance())!.transactions.last;
    expect(saved.date, now);
    expect(saved.kind, FinanceKind.income);
    await tap(keyed('finance-back'));
    expect(keyed('finance-workspace'), findsNothing);
    expect(keyed('notes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Finance calendar fills the viewport and fits income in day tiles',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklist.welcome.v1': true,
      'checklist.lastSeenVersion.v1': checklistRelease,
      'checklist.theme.v1': 'sv',
    });
    final now = DateTime.now();
    final start = DateTime(now.year, now.month);
    final store = LocalStore();
    await store.saveFinance(FinanceLedger(currency: 'GBP', transactions: [
      for (var index = 0; index < 12; index++)
        FinanceTransaction(
            id: 'income-$index',
            kind: FinanceKind.income,
            date: start,
            amount: 125 + index,
            category: 'Salary',
            note: ''),
      FinanceTransaction(
          id: 'single-income',
          kind: FinanceKind.income,
          date: start.add(const Duration(days: 1)),
          amount: 875,
          category: 'Salary',
          note: ''),
    ]));
    tester.view.physicalSize = const Size(360, 750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ChecklistApp());
    await tester.pumpAndSettle();
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(keyed('workspace-finance-button'));
    await tester.pumpAndSettle();

    final bar = tester.getRect(keyed('finance-period-bar'));
    final segments = [
      for (final period in ['daily', 'calendar', 'monthly', 'total', 'notes'])
        tester.getRect(keyed('finance-period-$period')),
    ];
    expect(segments.first.left, bar.left);
    expect(segments.last.right, bar.right);
    for (var index = 1; index < segments.length; index++) {
      expect(segments[index].left, closeTo(segments[index - 1].right, .01));
      expect(segments[index].width, closeTo(segments.first.width, .01));
    }
    await tester.tap(keyed('finance-period-calendar'));
    await tester.pumpAndSettle();
    final grid = tester.getRect(keyed('finance-calendar-grid'));
    final add = keyed('finance-add-transaction');
    expect(grid.height, greaterThan(390));
    expect(tester.getTopLeft(add).dy - grid.bottom, inInclusiveRange(0, 15));
    final frame = tester.widget<FloatingActionButton>(add).shape;
    expect(frame, isA<RoundedRectangleBorder>());
    expect((frame as RoundedRectangleBorder).side.width, 2);
    expect(
        find.descendant(
            of: keyed('finance-calendar-day-1'), matching: find.text('...')),
        findsOneWidget);
    expect(
        find.descendant(
            of: keyed('finance-calendar-day-2'), matching: find.text('£8.75')),
        findsOneWidget);

    tester.view.physicalSize = const Size(320, 750);
    await tester.pumpAndSettle();
    final stacked = keyed('finance-month-stacked');
    final month = find.descendant(of: stacked, matching: find.byType(Text));
    expect(month, findsNWidgets(2));
    expect(tester.widget<Text>(month.last).data, '${now.year}');
    expect(tester.getBottomLeft(month.first).dy,
        lessThanOrEqualTo(tester.getTopLeft(month.last).dy));
    expect(tester.takeException(), isNull);
  });
}
