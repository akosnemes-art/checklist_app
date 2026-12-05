part of 'main.dart';

enum _FinanceView { transactions, stats, settings }

enum _FinancePeriod {
  daily('daily'),
  calendar('calendar'),
  monthly('monthly'),
  total('total'),
  notes('notes');

  const _FinancePeriod(this.label);
  final String label;
}

class _FinanceWorkspace extends StatefulWidget {
  const _FinanceWorkspace(this.store);

  final LocalStore store;

  @override
  State<_FinanceWorkspace> createState() => _FinanceWorkspaceState();
}

class _FinanceWorkspaceState extends State<_FinanceWorkspace> {
  late Future<FinanceLedger?> _load = widget.store.loadFinance();
  FinanceLedger? _edited;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  DateTime get _month => financeMonth(_date);
  _FinanceView _view = _FinanceView.transactions;
  _FinancePeriod _period = _FinancePeriod.daily;
  FinanceKind? _filter;
  String? _accountFilter;
  String _query = '';
  int? _expandedMonth;
  bool _searching = false;
  bool _yearly = false;
  bool _showIncome = false;
  bool _saving = false;

  Future<bool> _save(FinanceLedger updated) async {
    if (_saving) return false;
    setState(() => _saving = true);
    try {
      await widget.store.saveFinance(updated);
      if (mounted) setState(() => _edited = updated);
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Could not save finance data.')),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _transaction(FinanceLedger ledger,
      {FinanceTransaction? entry, FinanceTransaction? template}) async {
    final result = await showDialog<List<FinanceTransaction>>(
      context: context,
      builder: (context) => _FinanceTransactionDialog(
        entry: entry,
        template: template,
        ledger: ledger,
      ),
    );
    if (!mounted || result == null) return;
    final saved = await _save(ledger.copyWith(transactions: [
      ...ledger.transactions.where((item) => item.id != result.first.id),
      ...result,
    ]));
    if (mounted && saved) {
      setState(() {
        _date = result.first.date;
        _filter = null;
        _accountFilter = null;
        _query = '';
        _searching = false;
      });
    }
  }

  Future<void> _delete(FinanceLedger ledger, FinanceTransaction entry) async {
    if (!await _confirmFinance(context, 'Delete transaction?') || !mounted) {
      return;
    }
    await _save(ledger.copyWith(transactions: [
      ...ledger.transactions.where((item) => item.id != entry.id),
    ]));
  }

  Future<void> _bookmarks(FinanceLedger ledger) async {
    final bookmarked =
        ledger.transactions.where((entry) => entry.favourite).toList();
    final selected = await showDialog<FinanceTransaction>(
      context: context,
      builder: (context) => _popupAlert(
        context,
        title: const AppText('saved transactions'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bookmarked.isEmpty)
              const AppText('Star a transaction to reuse it here.'),
            for (final entry in bookmarked)
              ListTile(
                title: entry.kind == FinanceKind.transfer
                    ? const AppText('transfer')
                    : Text(entry.category),
                subtitle:
                    Text(_financeMoney(context, ledger.currency)(entry.amount)),
                onTap: () => Navigator.pop(context, entry),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('close')),
        ],
      ),
    );
    if (selected != null && mounted) {
      await _transaction(ledger, template: selected);
    }
  }

  Future<void> _budget(FinanceLedger ledger, [FinanceBudget? current]) async {
    final result = await showDialog<({FinanceBudget? budget, bool remove})>(
      context: context,
      builder: (context) => _FinanceBudgetDialog(
        ledger: ledger,
        month: _month,
        budget: current,
      ),
    );
    if (result == null || !mounted) return;
    final updated = result.budget;
    await _save(ledger.copyWith(budgets: [
      for (final item in ledger.budgets)
        if (item.key != current?.key && item.key != updated?.key) item,
      if (!result.remove && updated != null) updated,
    ]));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<FinanceLedger?>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () =>
                      setState(() => _load = widget.store.loadFinance()),
                  child: const AppText(
                      'Could not open finance data. Tap to retry.'),
                ),
              ),
            );
          }
          final locale =
              WidgetsBinding.instance.platformDispatcher.locale.toString();
          final currency =
              NumberFormat.simpleCurrency(locale: locale).currencyName;
          final ledger = _edited ??
              snapshot.data ??
              FinanceLedger(
                currency:
                    financeCurrencies.contains(currency) ? currency! : 'GBP',
              );
          return _workspace(context, ledger);
        },
      );

  Widget _workspace(BuildContext context, FinanceLedger ledger) {
    final theme = Theme.of(context);
    final showAdd = _view == _FinanceView.transactions;
    final money = _financeMoney(context, ledger.currency);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        key: const ValueKey('finance-workspace'),
        floatingActionButton: showAdd
            ? FloatingActionButton(
                key: const ValueKey('finance-add-transaction'),
                tooltip: localizeText(context, 'add transaction'),
                backgroundColor: theme.appearance == AppTheme.sv
                    ? _svControlFace(theme)
                    : theme.colorScheme.primary,
                foregroundColor: theme.appearance == AppTheme.sv
                    ? _svControlInk(theme)
                    : _contrastingInk(theme.colorScheme.primary),
                shape: switch (theme.appearance) {
                  AppTheme.cyberpunk => _cyberpunkBevel,
                  AppTheme.sv => _svControlFrame(theme),
                  _ =>
                    RoundedRectangleBorder(borderRadius: _pastelRadius(theme)),
                },
                onPressed: _saving ? null : () => _transaction(ledger),
                child: const _AppIcon(Icons.add),
              )
            : null,
        bottomNavigationBar: Material(
          color: theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Divider(
                    height: 1,
                    color: theme.colorScheme.outline.withValues(alpha: .5)),
                IntrinsicHeight(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      SizedBox(
                        width: 44,
                        child: IconButton(
                          key: const ValueKey('finance-back'),
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          style:
                              IconButton.styleFrom(shape: _pastelShape(theme)),
                          onPressed: _saving
                              ? null
                              : () => Navigator.maybePop(context),
                          icon: const _AppIcon(Icons.arrow_back_rounded,
                              size: 20),
                        ),
                      ),
                      for (final (tab, label, icon) in [
                        (
                          _FinanceView.transactions,
                          'transactions',
                          Icons.receipt_long_outlined
                        ),
                        (_FinanceView.stats, 'stats', Icons.pie_chart_outline),
                        (
                          _FinanceView.settings,
                          'settings',
                          Icons.settings_outlined
                        ),
                      ])
                        Expanded(
                          child: Semantics(
                            selected: _view == tab,
                            child: TextButton(
                              key: ValueKey('finance-tab-${tab.name}'),
                              style: TextButton.styleFrom(
                                side: BorderSide.none,
                                foregroundColor: _view == tab
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 7, horizontal: 3),
                              ),
                              onPressed: () => setState(() => _view = tab),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _AppIcon(icon,
                                      size: 20, active: _view == tab),
                                  const SizedBox(height: 2),
                                  AppText(label, textAlign: TextAlign.center),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ])),
              ],
            ),
          ),
        ),
        body: _AppearanceBackdrop(
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _workspaceContents(context, ledger, money),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _workspaceContents(
      BuildContext context, FinanceLedger ledger, _FinanceMoney money) {
    if (_view != _FinanceView.transactions) {
      return ListView(
        key: ValueKey('finance-scroll-${_view.name}'),
        padding: const EdgeInsets.fromLTRB(13, 3, 13, 18),
        children: _view == _FinanceView.stats
            ? _statistics(context, ledger, money)
            : _settings(ledger, money),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 3, 13, 0),
      child: LayoutBuilder(
        builder: (context, size) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: size.maxHeight * .65),
              child: SingleChildScrollView(
                primary: false,
                child: _activityControls(context, ledger),
              ),
            ),
            Expanded(
              child: _FinanceActivityPages(
                period: _period,
                onChanged: (period) => setState(() => _period = period),
                pageBuilder: (context, period) =>
                    _activityPage(context, ledger, money, period),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityControls(BuildContext context, FinanceLedger ledger) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _periodHeader(context,
            year: _period == _FinancePeriod.monthly,
            trailing: [
              IconButton(
                key: const ValueKey('finance-bookmarks'),
                tooltip: localizeText(context, 'saved transactions'),
                icon: const _AppIcon(Icons.star_border),
                onPressed: _saving ? null : () => _bookmarks(ledger),
              ),
              IconButton(
                tooltip: localizeText(context, 'search transactions'),
                icon: _AppIcon(_searching ? Icons.close : Icons.search),
                onPressed: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) _query = '';
                }),
              ),
              PopupMenuButton<String>(
                tooltip: localizeText(context, 'filter transactions'),
                icon: _AppIcon(Icons.tune, active: _filter != null),
                onSelected: (kind) => setState(() => _filter =
                    kind.isEmpty ? null : FinanceKind.values.byName(kind)),
                itemBuilder: (context) => [
                  for (final (kind, label) in [
                    (null, 'all transactions'),
                    (FinanceKind.expense, 'expenses'),
                    (FinanceKind.income, 'income'),
                    (FinanceKind.transfer, 'transfers'),
                  ])
                    _appCheckedMenuItem(context,
                        value: kind?.name ?? '',
                        checked: kind == _filter,
                        child: AppText(label)),
                ],
              ),
            ]),
        if (_searching)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TextFormField(
              initialValue: _query,
              autofocus: true,
              decoration: InputDecoration(
                  labelText: localizeText(context, 'search transactions')),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        if (_accountFilter != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InputChip(
              label: Text(_accountLabel(context, ledger, _accountFilter!)),
              onDeleted: () => setState(() => _accountFilter = null),
            ),
          ),
        _financePanel(
          theme,
          Row(
            key: const ValueKey('finance-period-bar'),
            children: [
              for (final period in _FinancePeriod.values)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: period == _FinancePeriod.values.last
                          ? null
                          : BorderDirectional(
                              end: BorderSide(
                                  color:
                                      scheme.outline.withValues(alpha: .42))),
                    ),
                    child: Semantics(
                      key: ValueKey('finance-period-selection-${period.name}'),
                      selected: period == _period,
                      child: TextButton(
                        key: ValueKey('finance-period-${period.name}'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          side: BorderSide.none,
                          backgroundColor: period == _period
                              ? scheme.primary.withValues(alpha: .20)
                              : null,
                          foregroundColor: period == _period
                              ? scheme.primary
                              : scheme.onSurface,
                        ),
                        onPressed: () => setState(() => _period = period),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AppText(period.label),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _activityPage(BuildContext context, FinanceLedger ledger,
      _FinanceMoney money, _FinancePeriod period) {
    final summary = period == _FinancePeriod.monthly
        ? FinanceMonthSummary.fromEntries(
            ledger.transactions.where((entry) => entry.date.year == _date.year))
        : FinanceMonthSummary(ledger, _month);
    final query = _query.trim().toLowerCase();
    final visible = summary.transactions
        .where((item) =>
            (_filter == null || _filter == item.kind) &&
            (_accountFilter == null ||
                _accountFilter == item.account ||
                _accountFilter == item.destination) &&
            (query.isEmpty ||
                [
                  item.category,
                  item.note,
                  item.description,
                  ...item.tags,
                  _accountLabel(context, ledger, item.account)
                ].any((value) => value.toLowerCase().contains(query))))
        .toList();
    final totals = Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 9),
      child: _financeTotals(context, summary, money),
    );
    return CustomScrollView(
      key: PageStorageKey('finance-scroll-${period.name}'),
      slivers: [
        SliverToBoxAdapter(child: totals),
        if (period == _FinancePeriod.calendar)
          SliverLayoutBuilder(
            builder: (context, constraints) {
              const floatingButtonSpace = 78.0;
              final gridHeight = math.max(
                _financeCalendarWeeks * 48.0 + 34,
                constraints.viewportMainAxisExtent -
                    constraints.precedingScrollExtent -
                    floatingButtonSpace,
              );
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: floatingButtonSpace),
                  child: SizedBox(
                    height: gridHeight,
                    child: _financeCalendar(context, visible, money),
                  ),
                ),
              );
            },
          ),
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 84),
          sliver: SliverList.list(
            children: switch (period) {
              _FinancePeriod.daily => _dayRows(context, ledger, visible, money),
              _FinancePeriod.calendar => _dayRows(
                  context,
                  ledger,
                  visible.where((item) => item.date.day == _date.day).toList(),
                  money),
              _FinancePeriod.monthly => _monthRows(context, visible, money),
              _FinancePeriod.total => _budgets(context, ledger, summary, money),
              _FinancePeriod.notes => _dayRows(
                  context,
                  ledger,
                  visible
                      .where((item) =>
                          item.note.isNotEmpty || item.description.isNotEmpty)
                      .toList(),
                  money),
            },
          ),
        ),
      ],
    );
  }

  Widget _periodHeader(BuildContext context,
      {required bool year, List<Widget> trailing = const []}) {
    final labels = MaterialLocalizations.of(context);
    final previous = year
        ? DateTime(_date.year - 1, _date.month)
        : DateUtils.addMonthsToMonthDate(_date, -1);
    final next = year
        ? DateTime(_date.year + 1, _date.month)
        : DateUtils.addMonthsToMonthDate(_date, 1);
    return Row(children: [
      IconButton(
        key: const ValueKey('finance-previous-month'),
        tooltip: year
            ? localizeText(context, 'previous year')
            : labels.previousMonthTooltip,
        onPressed:
            previous.year < 1 ? null : () => setState(() => _date = previous),
        icon: const _AppIcon(Icons.chevron_left_rounded),
      ),
      Expanded(
        child: _periodLabel(context, labels, year: year),
      ),
      IconButton(
        key: const ValueKey('finance-next-month'),
        tooltip:
            year ? localizeText(context, 'next year') : labels.nextMonthTooltip,
        onPressed: next.year > 9999 ? null : () => setState(() => _date = next),
        icon: const _AppIcon(Icons.chevron_right_rounded),
      ),
      ...trailing,
    ]);
  }

  Widget _periodLabel(BuildContext context, MaterialLocalizations labels,
      {required bool year}) {
    final theme = Theme.of(context);
    final title = theme.textTheme.titleMedium;
    final yearText = labels.formatYear(_date);
    final dateText = year ? yearText : labels.formatMonthYear(_date);
    final singleLine = Text(
      dateText,
      key: const ValueKey('finance-month'),
      style: title,
      maxLines: 2,
      textAlign: TextAlign.center,
    );
    if (year) return singleLine;
    return LayoutBuilder(builder: (context, size) {
      final measure = TextPainter(
        text: TextSpan(text: dateText, style: title),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = measure.width <= size.maxWidth;
      measure.dispose();
      if (fits) return singleLine;

      final locale = Localizations.localeOf(context).toString();
      return Semantics(
        label: dateText,
        excludeSemantics: true,
        child: Column(
          key: const ValueKey('finance-month-stacked'),
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(DateFormat.LLLL(locale).format(_date), style: title),
            ),
            Text(yearText, style: theme.textTheme.labelSmall),
          ],
        ),
      );
    });
  }

  List<Widget> _dayRows(BuildContext context, FinanceLedger ledger,
      List<FinanceTransaction> entries, _FinanceMoney money) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final groups = <DateTime, List<FinanceTransaction>>{};
    for (final entry in entries) {
      (groups[entry.date] ??= []).add(entry);
    }
    return [
      if (entries.isEmpty)
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: AppText('No transactions to show.')),
      for (final group in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 2),
          child: Text(labels.formatFullDate(group.key),
              style: theme.textTheme.labelLarge),
        ),
        for (final item in group.value)
          ListTile(
            key: ValueKey('finance-transaction-${item.id}'),
            contentPadding: const EdgeInsetsDirectional.only(start: 2),
            title: item.kind == FinanceKind.transfer
                ? const AppText('transfer')
                : Text(item.category),
            subtitle: Text([
              _accountLabel(context, ledger, item.account) +
                  (item.destination == null
                      ? ''
                      : ' → ${_accountLabel(context, ledger, item.destination!)}'),
              if (item.minute case final minute?)
                labels.formatTimeOfDay(
                    TimeOfDay(hour: minute ~/ 60, minute: minute % 60)),
              if (item.note.isNotEmpty) item.note,
              if (item.description.isNotEmpty) item.description,
              ...item.tags.map((tag) => '#$tag'),
            ].join(' · ')),
            onTap: _saving ? null : () => _transaction(ledger, entry: item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(money(item.kind == FinanceKind.expense
                    ? -item.amount
                    : item.amount)),
                PopupMenuButton<bool>(
                  tooltip: localizeText(context, 'transaction options'),
                  enabled: !_saving,
                  onSelected: (edit) => edit
                      ? _transaction(ledger, entry: item)
                      : _delete(ledger, item),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: true, child: AppText('edit')),
                    PopupMenuItem(value: false, child: AppText('delete')),
                  ],
                  icon: const _AppIcon(Icons.more_vert),
                ),
              ],
            ),
          ),
      ],
    ];
  }

  int get _financeCalendarWeeks =>
      (_month.weekday -
          DateTime.monday +
          DateUtils.getDaysInMonth(_date.year, _date.month) +
          6) ~/
      7;

  Widget _financeCalendar(BuildContext context,
      List<FinanceTransaction> entries, _FinanceMoney money) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final offset = _month.weekday - DateTime.monday;
    final days = DateUtils.getDaysInMonth(_date.year, _date.month);
    final byDay = <int, List<FinanceTransaction>>{};
    for (final entry in entries) {
      (byDay[entry.date.day] ??= []).add(entry);
    }
    return _financePanel(
      theme,
      Column(
        key: const ValueKey('finance-calendar-grid'),
        children: [
          SizedBox(
            height: 22,
            child: Row(children: [
              for (var index = 0; index < 7; index++)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(labels.narrowWeekdays[(index + 1) % 7]),
                    ),
                  ),
                ),
            ]),
          ),
          for (var row = 0; row < _financeCalendarWeeks; row++)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: switch (row * 7 + col - offset + 1) {
                        final day when day >= 1 && day <= days => _financeDay(
                            context, day, byDay[day] ?? const [], money),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
      padding: const EdgeInsets.all(6),
    );
  }

  Widget _financeDay(BuildContext context, int day,
      List<FinanceTransaction> entries, _FinanceMoney money) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final date = DateTime(_date.year, _date.month, day);
    final incomes = [
      for (final entry in entries)
        if (entry.kind == FinanceKind.income) money(entry.amount),
    ];
    return Semantics(
      selected: _date.day == day,
      label: labels.formatFullDate(date),
      child: TextButton(
        key: ValueKey('finance-calendar-day-$day'),
        style: TextButton.styleFrom(
          side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: .3)),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: theme.colorScheme.onSurface,
          backgroundColor: _date.day == day
              ? theme.colorScheme.primary.withValues(alpha: .18)
              : null,
        ),
        onPressed: () => setState(() => _date = date),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 17,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(labels.formatDecimal(day)),
              ),
            ),
            if (incomes.isNotEmpty)
              Expanded(child: _FinanceDayAmounts(amounts: incomes))
            else if (entries.isNotEmpty)
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(labels.formatDecimal(entries.length),
                        style: theme.textTheme.labelSmall),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _monthRows(BuildContext context,
      List<FinanceTransaction> entries, _FinanceMoney money) {
    final labels = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final byMonth = <int, List<FinanceTransaction>>{};
    for (final item in entries) {
      (byMonth[item.date.month] ??= []).add(item);
    }
    return [
      for (var month = 12; month >= 1; month--)
        _financeMonthRow(
            context, month, byMonth[month] ?? const [], money, labels, locale),
    ];
  }

  Widget _financeMonthRow(
      BuildContext context,
      int number,
      List<FinanceTransaction> entries,
      _FinanceMoney money,
      MaterialLocalizations labels,
      String locale) {
    final month = DateTime(_date.year, number);
    final end = DateTime(month.year, month.month + 1, 0);
    final weeks = <DateTime, List<FinanceTransaction>>{};
    for (var day = month;
        !day.isAfter(end);
        day = DateUtils.addDaysToDate(day, 1)) {
      weeks.putIfAbsent(calendarWeekStart(day), () => []);
    }
    for (final entry in entries) {
      weeks[calendarWeekStart(entry.date)]!.add(entry);
    }
    return Column(children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        key: ValueKey('finance-month-row-$number'),
        title: Text(DateFormat.MMMM(locale).format(month)),
        subtitle: _financeTotals(
            context, FinanceMonthSummary.fromEntries(entries), money,
            compact: true),
        trailing: _AppIcon(
            _expandedMonth == number ? Icons.expand_less : Icons.expand_more),
        onTap: () => setState(
            () => _expandedMonth = _expandedMonth == number ? null : number),
      ),
      if (_expandedMonth == number)
        for (final week in weeks.entries.toList().reversed)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 3, 4, 8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                      '${labels.formatShortDate(week.key.isBefore(month) ? month : week.key)} – '
                      '${labels.formatShortDate(DateUtils.addDaysToDate(week.key, 6).isAfter(end) ? end : DateUtils.addDaysToDate(week.key, 6))}'),
                  _financeTotals(context,
                      FinanceMonthSummary.fromEntries(week.value), money,
                      compact: true),
                ]),
          ),
      const Divider(height: 1),
    ]);
  }

  List<Widget> _budgets(BuildContext context, FinanceLedger ledger,
      FinanceMonthSummary summary, _FinanceMoney money) {
    final limits = ledger.budgets.where((item) => item.month == _month).toList()
      ..sort((a, b) => (a.category ?? '').compareTo(b.category ?? ''));
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton(
          key: const ValueKey('finance-set-budget'),
          onPressed: _saving ? null : () => _budget(ledger),
          child: const AppText('set budget'),
        ),
      ),
      if (limits.isEmpty)
        const AppText('Set a limit for the month or a spending category.'),
      for (final limit in limits)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _financePanel(
            Theme.of(context),
            _financeBudgetRow(context, limit, summary.spentOn(limit.category),
                money, _saving ? null : () => _budget(ledger, limit)),
          ),
        ),
    ];
  }

  List<Widget> _statistics(
          BuildContext context, FinanceLedger ledger, _FinanceMoney money) =>
      [
        _periodHeader(context, year: _yearly, trailing: [
          PopupMenuButton<bool>(
            key: const ValueKey('finance-stats-period'),
            tooltip: localizeText(context, 'stats period'),
            initialValue: _yearly,
            onSelected: (value) => setState(() => _yearly = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: false, child: AppText('monthly')),
              PopupMenuItem(value: true, child: AppText('yearly')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: AppText(_yearly ? 'yearly' : 'monthly'),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        if (_yearly)
          _FinanceYearStats(
            ledger: ledger,
            year: _date.year,
            money: money,
            onMonth: (month) => setState(() {
              _date = DateTime(_date.year, month);
              _yearly = false;
            }),
          )
        else
          _FinancePie(
            summary: FinanceMonthSummary(ledger, _month),
            income: _showIncome,
            money: money,
            onIncomeChanged: (value) => setState(() => _showIncome = value),
          ),
      ];

  List<Widget> _settings(FinanceLedger ledger, _FinanceMoney money) => [
        _FinanceSettings(
          ledger: ledger,
          money: money,
          onSave: _save,
          disabled: _saving,
          onAccount: (id) => setState(() {
            _view = _FinanceView.transactions;
            _period = _FinancePeriod.daily;
            _accountFilter = id;
          }),
        ),
      ];
}

class _FinanceActivityPages extends StatefulWidget {
  const _FinanceActivityPages({
    required this.period,
    required this.onChanged,
    required this.pageBuilder,
  });

  final _FinancePeriod period;
  final ValueChanged<_FinancePeriod> onChanged;
  final Widget Function(BuildContext, _FinancePeriod) pageBuilder;

  @override
  State<_FinanceActivityPages> createState() => _FinanceActivityPagesState();
}

class _FinanceActivityPagesState extends State<_FinanceActivityPages> {
  late final _pages = PageController(initialPage: widget.period.index);
  double _drag = 0;

  @override
  void didUpdateWidget(covariant _FinanceActivityPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period == widget.period) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients) return;
      final target = widget.period.index;
      if (_pages.page?.round() != target) _pages.jumpToPage(target);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const key = ValueKey('finance-period-swipe');
    if (MediaQuery.disableAnimationsOf(context)) {
      return GestureDetector(
        key: key,
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) => _drag = 0,
        onHorizontalDragUpdate: (details) => _drag += details.primaryDelta ?? 0,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (_drag.abs() < 34 && velocity.abs() < 250) return;
          final movement = _drag.abs() >= 34 ? _drag : velocity;
          final forward = (movement < 0) !=
              (Directionality.of(context) == TextDirection.rtl);
          final next = widget.period.index + (forward ? 1 : -1);
          if (next >= 0 && next < _FinancePeriod.values.length) {
            widget.onChanged(_FinancePeriod.values[next]);
          }
        },
        child: widget.pageBuilder(context, widget.period),
      );
    }
    return PageView.builder(
      key: key,
      controller: _pages,
      itemCount: _FinancePeriod.values.length,
      onPageChanged: (index) {
        final period = _FinancePeriod.values[index];
        if (period != widget.period) widget.onChanged(period);
      },
      itemBuilder: (context, index) =>
          widget.pageBuilder(context, _FinancePeriod.values[index]),
    );
  }
}

class _FinanceDayAmounts extends StatelessWidget {
  const _FinanceDayAmounts({required this.amounts});

  final List<String> amounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(height: 1.1);
    final scale = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final line = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: direction,
      textScaler: scale,
    );
    final lineHeight = line.preferredLineHeight;
    line.dispose();
    return LayoutBuilder(
      builder: (context, size) {
        final capacity = (size.maxHeight / lineHeight).floor();
        if (capacity < 1) return const SizedBox.shrink();
        final overflow = amounts.length > capacity;
        return Semantics(
          label: amounts.join(', '),
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final amount
                  in amounts.take(overflow ? capacity - 1 : capacity))
                Text(amount,
                    style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (overflow) Text('...', style: style, maxLines: 1),
            ],
          ),
        );
      },
    );
  }
}

typedef _FinanceMoney = String Function(int);

_FinanceMoney _financeMoney(BuildContext context, String currency) {
  final format = NumberFormat.simpleCurrency(
    locale: Localizations.localeOf(context).toString(),
    name: currency,
    decimalDigits: 2,
  );
  return (minor) => format.format(minor / 100);
}

Future<bool> _confirmFinance(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _popupAlert(
        context,
        title: AppText(title),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const AppText('delete')),
        ],
      ),
    ) ??
    false;

Widget _financeTotals(
    BuildContext context, FinanceMonthSummary summary, _FinanceMoney money,
    {bool compact = false}) {
  final theme = Theme.of(context);
  final row = Row(children: [
    for (final (label, amount, ink) in [
      ('income', summary.income, theme.colorScheme.primary),
      ('expenses', summary.expenses, theme.colorScheme.error),
      ('balance', summary.balance, theme.colorScheme.onSurface),
    ])
      Expanded(
        child: Column(
          children: [
            AppText(label,
                textAlign: TextAlign.center, style: theme.textTheme.labelSmall),
            FittedBox(
              child: Text(
                money(amount),
                key: compact ? null : ValueKey('finance-total-$label'),
                style: (compact
                        ? theme.textTheme.bodyMedium
                        : theme.textTheme.titleMedium)
                    ?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
  ]);
  return compact ? row : _financePanel(theme, row);
}

Widget _financeBudgetRow(BuildContext context, FinanceBudget budget, int spent,
    _FinanceMoney money, VoidCallback? edit) {
  final theme = Theme.of(context);
  final remaining = budget.limit - spent;
  final category = budget.category;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(children: [
        Expanded(
            child: category == null
                ? const AppText('overall budget')
                : Text(category)),
        IconButton(
            tooltip: localizeText(context, 'edit budget'),
            onPressed: edit,
            icon: const _AppIcon(Icons.edit_outlined)),
      ]),
      LinearProgressIndicator(
        value: (spent / budget.limit).clamp(0, 1).toDouble(),
        color:
            remaining < 0 ? theme.colorScheme.error : theme.colorScheme.primary,
        borderRadius: _pastelRadius(theme),
      ),
      const SizedBox(height: 5),
      AppText('{spent} of {limit}',
          arguments: {'spent': money(spent), 'limit': money(budget.limit)}),
      AppText(remaining >= 0 ? '{amount} left' : '{amount} over budget',
          arguments: {'amount': money(remaining.abs())}),
    ],
  );
}

Widget _financePanel(
  ThemeData theme,
  Widget child, {
  EdgeInsets padding = const EdgeInsets.all(12),
}) {
  return _taskSurface(
    theme,
    DecoratedBox(
      decoration: ShapeDecoration(
        shape: theme.appearance == AppTheme.pastel ||
                theme.appearance == AppTheme.sv
            ? const RoundedRectangleBorder()
            : theme.dialogTheme.shape!,
        color: theme.appearance == AppTheme.pastel ||
                theme.appearance == AppTheme.sv
            ? Colors.transparent
            : theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface,
      ),
      child: Padding(
        padding: padding,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
    completed: false,
  );
}

class _FinanceIcon extends StatelessWidget {
  const _FinanceIcon();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pixel = theme.appearance == AppTheme.pixel;
    final ink = switch (theme.appearance) {
      AppTheme.cyberpunk => _cyberpunkRed,
      AppTheme.sv => _svControlInk(theme),
      _ => _calendarIconColour(theme) ?? theme.colorScheme.onSurface,
    };
    final icon = CustomPaint(
      size: const Size.square(23),
      painter: _FinanceIconPainter(ink, pixel),
    );
    return theme.isCopper ? _CopperGlyph(child: icon) : icon;
  }
}

// Material Symbols finance, copyright Google, Apache 2.0.
class _FinanceIconPainter extends CustomPainter {
  const _FinanceIconPainter(this.ink, this.pixel);

  final Color ink;
  final bool pixel;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = ink
      ..isAntiAlias = !pixel;
    final axes = Path()
      ..moveTo(3, 3)
      ..lineTo(5, 3)
      ..lineTo(5, 19)
      ..lineTo(21, 19)
      ..lineTo(21, 21)
      ..lineTo(5, 21)
      ..quadraticBezierTo(3, 21, 3, 19)
      ..close();
    canvas.drawPath(axes, paint);
    canvas.drawRect(const Rect.fromLTRB(6, 9, 10, 18), paint);
    canvas.drawRect(const Rect.fromLTRB(11, 4, 15, 18), paint);
    canvas.drawRect(const Rect.fromLTRB(16, 13, 20, 18), paint);
  }

  @override
  bool shouldRepaint(_FinanceIconPainter old) =>
      ink != old.ink || pixel != old.pixel;
}
