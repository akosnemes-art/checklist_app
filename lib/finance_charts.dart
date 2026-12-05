part of 'main.dart';

class _FinancePie extends StatefulWidget {
  const _FinancePie({
    required this.summary,
    required this.income,
    required this.money,
    required this.onIncomeChanged,
  });

  final FinanceMonthSummary summary;
  final bool income;
  final _FinanceMoney money;
  final ValueChanged<bool> onIncomeChanged;

  @override
  State<_FinancePie> createState() => _FinancePieState();
}

class _FinancePieState extends State<_FinancePie> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data =
        widget.income ? widget.summary.earnings : widget.summary.spending;
    final total =
        widget.income ? widget.summary.income : widget.summary.expenses;
    final order = data.keys.toList()..sort();
    final color = HSLColor.fromColor(theme.colorScheme.primary);
    final ranked = data.entries.toList()
      ..sort((a, b) {
        final amount = b.value.amount.compareTo(a.value.amount);
        return amount == 0 ? a.key.compareTo(b.key) : amount;
      });
    final slices = [
      for (final item in ranked)
        (
          key: item.key,
          name: item.value.name,
          amount: item.value.amount,
          colour: color
              .withHue((color.hue + order.indexOf(item.key) * 137.5) % 360)
              .withSaturation(color.saturation.clamp(.50, .86))
              .withLightness(theme.brightness == Brightness.dark ? .60 : .46)
              .toColor(),
        ),
    ];
    final selected = slices.indexWhere((item) => item.key == _selected);
    final format = NumberFormat.decimalPercentPattern(
      locale: Localizations.localeOf(context).toString(),
      decimalDigits: 1,
    );
    final chart = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(
              child: AppText(
                  widget.income ? 'income by category' : 'spending by category',
                  style: theme.textTheme.titleMedium)),
          Text(widget.money(total), style: theme.textTheme.titleMedium),
        ]),
        if (total == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: AppText(widget.income
                ? 'No income this month.'
                : 'No expenses this month.'),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Center(
              child: GestureDetector(
                onTapUp: (details) {
                  const extent = 198.0;
                  final point = details.localPosition -
                      const Offset(extent / 2, extent / 2);
                  if (point.distance > extent / 2) return;
                  var angle = (math.atan2(point.dy, point.dx) + math.pi / 2) %
                      (2 * math.pi);
                  for (final slice in slices) {
                    angle -= slice.amount / total * 2 * math.pi;
                    if (angle < 0) {
                      setState(() => _selected =
                          _selected == slice.key ? null : slice.key);
                      break;
                    }
                  }
                },
                child: CustomPaint(
                  key: const ValueKey('finance-pie-chart'),
                  size: const Size.square(198),
                  painter: _FinancePiePainter(
                    [for (final item in slices) item.amount / total],
                    [for (final item in slices) item.colour],
                    selected,
                    theme.colorScheme.surface,
                  ),
                ),
              ),
            ),
          ),
          for (final item in slices)
            ListTile(
              key: ValueKey('finance-pie-category-${item.key}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              selected: item.key == _selected,
              onTap: () => setState(
                  () => _selected = _selected == item.key ? null : item.key),
              leading: DecoratedBox(
                decoration: BoxDecoration(
                    color: item.colour,
                    borderRadius: _pastelRadius(theme, scale: .35)),
                child: const SizedBox.square(dimension: 14),
              ),
              title: Text(item.name),
              subtitle: Text(format.format(item.amount / total)),
              trailing: Text(widget.money(item.amount)),
            ),
        ],
      ],
    );
    final scheme = theme.colorScheme;
    return _financePanel(
      theme,
      Column(
        key: const ValueKey('finance-pie-panel'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            key: const ValueKey('finance-pie-selector'),
            children: [
              for (final (income, label) in [
                (true, 'income'),
                (false, 'expenses')
              ])
                Expanded(
                  child: Semantics(
                    selected: income == widget.income,
                    child: TextButton(
                      key: ValueKey('finance-pie-$label'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 8),
                        foregroundColor: income == widget.income
                            ? scheme.primary
                            : scheme.onSurface,
                        backgroundColor: income == widget.income
                            ? scheme.primary.withValues(alpha: .13)
                            : null,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                            borderRadius: _pastelRadius(theme, scale: .5)),
                      ),
                      onPressed: () {
                        if (widget.income == income) return;
                        setState(() => _selected = null);
                        widget.onIncomeChanged(income);
                      },
                      child: AppText(label, textAlign: TextAlign.center),
                    ),
                  ),
                ),
            ],
          ),
          Divider(height: 1, color: scheme.outline.withValues(alpha: .45)),
          Padding(padding: const EdgeInsets.all(12), child: chart),
        ],
      ),
      padding: EdgeInsets.zero,
    );
  }
}

class _FinancePiePainter extends CustomPainter {
  const _FinancePiePainter(this.values, this.colours, this.selected, this.edge);

  final List<double> values;
  final List<Color> colours;
  final int selected;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(1);
    var angle = -math.pi / 2;
    final paint = Paint();
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] * 2 * math.pi;
      canvas.drawArc(
          bounds,
          angle,
          sweep,
          true,
          paint
            ..style = PaintingStyle.fill
            ..color = colours[index].withValues(
                alpha: selected < 0 || selected == index ? 1 : .45));
      if (values.length > 1) {
        canvas.drawArc(
            bounds,
            angle,
            sweep,
            true,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..color = edge);
      }
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(_FinancePiePainter oldDelegate) => true;
}

class _FinanceYearStats extends StatelessWidget {
  const _FinanceYearStats(
      {required this.ledger,
      required this.year,
      required this.money,
      required this.onMonth});

  final FinanceLedger ledger;
  final int year;
  final _FinanceMoney money;
  final ValueChanged<int> onMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final names = DateFormat.MMMM(locale);
    final shortNames = DateFormat.MMM(locale);
    final months = [
      for (var month = 1; month <= 12; month++)
        FinanceMonthSummary(ledger, DateTime(year, month)),
    ];
    final peak = months.fold(0, (max, month) => math.max(max, month.expenses));
    final largest = months.fold(1,
        (max, month) => math.max(max, math.max(month.income, month.expenses)));
    final balance = [
      for (var index = 1; index <= 12; index++)
        ledger.netBefore(DateTime(year, index + 1))
    ];
    final wholeYear = FinanceMonthSummary.fromEntries(
        ledger.transactions.where((entry) => entry.date.year == year));
    final endBalance = balance.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _financeTotals(context, wholeYear, money),
        const SizedBox(height: 8),
        _financePanel(
            theme,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText('yearly spending', style: theme.textTheme.titleMedium),
                if (peak > 0) ...[
                  const AppText('highest spending'),
                  for (var index = 0; index < months.length; index++)
                    if (months[index].expenses == peak)
                      AppText('{month} · {amount}',
                          key: ValueKey('finance-peak-${index + 1}'),
                          arguments: {
                            'month': names.format(DateTime(year, index + 1)),
                            'amount': money(peak)
                          },
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: theme.colorScheme.primary)),
                ] else
                  const AppText('No expenses this year.'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 128,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var index = 0; index < months.length; index++)
                          Expanded(
                              child: InkWell(
                            onTap: () => onMonth(index + 1),
                            child: Column(
                              children: [
                                Expanded(
                                    child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    for (final (amount, colour) in [
                                      (
                                        months[index].income,
                                        theme.colorScheme.primary
                                      ),
                                      (
                                        months[index].expenses,
                                        theme.colorScheme.error
                                      ),
                                    ])
                                      Expanded(
                                          child: FractionallySizedBox(
                                        heightFactor: amount / largest,
                                        child: ColoredBox(color: colour),
                                      )),
                                    const SizedBox(width: 3),
                                  ],
                                )),
                                const SizedBox(height: 4),
                                FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                        shortNames
                                            .format(DateTime(year, index + 1)),
                                        style: theme.textTheme.labelSmall)),
                              ],
                            ),
                          )),
                      ]),
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 14, children: [
                  AppText('income',
                      style: TextStyle(color: theme.colorScheme.primary)),
                  AppText('expenses',
                      style: TextStyle(color: theme.colorScheme.error)),
                ]),
              ],
            )),
        const SizedBox(height: 8),
        _financePanel(
            theme,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText('balance trend', style: theme.textTheme.titleMedium),
                Text(money(endBalance)),
                const SizedBox(height: 10),
                SizedBox(
                    height: 98,
                    child: CustomPaint(
                      painter: _FinanceTrendPainter(balance,
                          theme.colorScheme.primary, theme.dividerColor),
                    )),
              ],
            )),
        for (var index = 0; index < months.length; index++)
          ListTile(
            key: ValueKey('finance-year-month-${index + 1}'),
            contentPadding: EdgeInsets.zero,
            title: Text(names.format(DateTime(year, index + 1))),
            subtitle: Text(money(months[index].expenses)),
            selected: peak > 0 && months[index].expenses == peak,
            trailing: const _AppIcon(Icons.chevron_right_rounded),
            onTap: () => onMonth(index + 1),
          ),
      ],
    );
  }
}

class _FinanceTrendPainter extends CustomPainter {
  const _FinanceTrendPainter(this.balance, this.ink, this.grid);

  final List<int> balance;
  final Color ink;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final max = balance.reduce(math.max);
    final min = balance.reduce(math.min);
    final span = math.max(1, max - min);
    final paint = Paint()
      ..color = grid.withValues(alpha: .4)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final points = [
      for (var i = 0; i < balance.length; i++)
        Offset(size.width * i / (balance.length - 1),
            size.height * (1 - (balance[i] - min) / span)),
    ];
    canvas.drawPoints(
        ui.PointMode.polygon,
        points,
        paint
          ..color = ink
          ..strokeWidth = 2);
    for (final point in points) {
      canvas.drawCircle(point, 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(_FinanceTrendPainter oldDelegate) => true;
}
