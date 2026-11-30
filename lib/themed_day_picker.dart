part of 'main.dart';

bool _usesThemedDayPicker(ThemeData theme) =>
    theme.appearance == AppTheme.pixel ||
    theme.appearance == AppTheme.cyberpunk ||
    theme.appearance == AppTheme.sv;

class _ThemedDayPicker extends StatefulWidget {
  const _ThemedDayPicker({
    super.key,
    required this.date,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.entryEditor = false,
  });

  final DateTime date;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final bool entryEditor;

  @override
  State<_ThemedDayPicker> createState() => _ThemedDayPickerState();
}

class _ThemedDayPickerState extends State<_ThemedDayPicker> {
  late DateTime _month = DateUtils.addMonthsToMonthDate(widget.date, 0);
  bool _years = false;

  void _go(int step) {
    final next = DateUtils.addMonthsToMonthDate(_month, step);
    if (!DateUtils.isSameMonth(next, widget.firstDate) &&
        next.isBefore(widget.firstDate)) {
      return;
    }
    if (next.isAfter(widget.lastDate)) return;
    setState(() => _month = next);
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scribbleDateSize = widget.entryEditor ? 23.0 : 19.0;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final offset = DateUtils.firstDayOffset(_month.year, _month.month, labels);
    final last = DateUtils.getDaysInMonth(_month.year, _month.month);
    Widget glyph(IconData icon, {bool active = false}) => widget.entryEditor
        ? _calendarIcon(theme, icon, size: 24, active: active)
        : _AppIcon(icon, active: active);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          Expanded(
            child: _IconPressScope(
              child: TextButton.icon(
                key: const ValueKey('themed-picker-years'),
                onPressed: () => setState(() => _years = !_years),
                icon: glyph(Icons.arrow_drop_down, active: _years),
                label: Text(labels.formatMonthYear(_month),
                    style: widget.entryEditor && theme.appearance == AppTheme.sv
                        ? const TextStyle(fontSize: 23)
                        : null,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
          if (!_years)
            for (final step in [-1, 1])
              IconButton(
                key: ValueKey('themed-picker-month-$step'),
                tooltip: step < 0
                    ? labels.previousMonthTooltip
                    : labels.nextMonthTooltip,
                onPressed: DateUtils.isSameMonth(
                        _month, step < 0 ? widget.firstDate : widget.lastDate)
                    ? null
                    : () => _go(step),
                icon: glyph((step < 0) != rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right),
              ),
        ]),
        if (_years)
          SizedBox(
            width: 360,
            height: 230,
            child: DatePickerTheme(
              data: DatePickerTheme.of(context).copyWith(
                yearStyle: theme.appearance == AppTheme.sv
                    ? theme.textTheme.bodyLarge
                        ?.copyWith(fontSize: scribbleDateSize)
                    : null,
              ),
              child: YearPicker(
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                selectedDate: _month,
                onChanged: (year) => setState(() {
                  final target = DateTime(year.year, _month.month);
                  _month = DateUtils.addMonthsToMonthDate(
                      target.isBefore(widget.firstDate)
                          ? widget.firstDate
                          : target.isAfter(widget.lastDate)
                              ? widget.lastDate
                              : target,
                      0);
                  _years = false;
                }),
              ),
            ),
          )
        else
          GestureDetector(
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() > 120) _go((velocity < 0) != rtl ? 1 : -1);
            },
            child: Column(
              children: [
                Row(children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                        child: Text(
                      labels
                          .narrowWeekdays[(i + labels.firstDayOfWeekIndex) % 7],
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium,
                    )),
                ]),
                for (var row = 0; row * 7 < offset + last; row++)
                  SizedBox(
                    height: theme.appearance == AppTheme.sv ? 48 : 36,
                    child: Row(children: [
                      for (var column = 0; column < 7; column++)
                        Expanded(
                          child: switch (row * 7 + column - offset + 1) {
                            final day when day >= 1 && day <= last =>
                              _dayButton(context,
                                  DateTime(_month.year, _month.month, day)),
                            _ => const SizedBox.shrink(),
                          },
                        ),
                    ]),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dayButton(BuildContext context, DateTime day) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final style = DatePickerTheme.of(context);
    final scribbleDateSize = widget.entryEditor ? 23.0 : 19.0;
    final selected = DateUtils.isSameDay(day, widget.date);
    final today = DateUtils.isSameDay(day, DateTime.now());
    final enabled =
        !day.isBefore(widget.firstDate) && !day.isAfter(widget.lastDate);
    final states = {
      if (selected) WidgetState.selected,
      if (!enabled) WidgetState.disabled
    };
    final foreground = (today
                ? style.todayForegroundColor
                : style.dayForegroundColor)
            ?.resolve(states) ??
        (selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface);
    final background =
        (today ? style.todayBackgroundColor : style.dayBackgroundColor)
                ?.resolve(states) ??
            (selected ? theme.colorScheme.primary : Colors.transparent);
    final shape = style.dayShape?.resolve(states) ??
        _copperFrame(
            theme,
            RoundedRectangleBorder(
                side: today
                    ? BorderSide(color: theme.colorScheme.primary)
                    : BorderSide.none));
    final VoidCallback? select = enabled ? () => widget.onChanged(day) : null;
    return Semantics(
      label: '${labels.formatDecimal(day.day)}, ${labels.formatFullDate(day)}',
      selected: selected,
      enabled: enabled,
      button: true,
      onTap: select,
      excludeSemantics: true,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          disabledForegroundColor: foreground.withValues(alpha: .35),
          backgroundColor: background,
          shape: shape,
          side: shape.side,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ).copyWith(
            backgroundBuilder: (context, states, child) =>
                child ?? const SizedBox.shrink()),
        onPressed: select,
        child: Text(
          labels.formatDecimal(day.day),
          style: style.dayStyle ??
              (theme.appearance == AppTheme.sv
                  ? theme.textTheme.bodyLarge
                      ?.copyWith(fontSize: scribbleDateSize)
                  : null),
        ),
      ),
    );
  }
}

class _ThemedDateDialog extends StatefulWidget {
  const _ThemedDateDialog(
      {required this.initial, required this.first, required this.last});

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_ThemedDateDialog> createState() => _ThemedDateDialogState();
}

class _ThemedDateDialogState extends State<_ThemedDateDialog> {
  late DateTime _date = widget.initial;
  bool _manual = false;
  final _form = GlobalKey<FormState>();

  bool _saveInput() {
    if (!_manual) return true;
    final form = _form.currentState!;
    if (!form.validate()) return false;
    form.save();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scribble = theme.appearance == AppTheme.sv;
    final editorText = scribble ? const TextStyle(fontSize: 24) : null;
    return _popupAlert(
      context,
      scrollable: true,
      title: Row(children: [
        Expanded(
            child: Text(labels.datePickerHelpText,
                style: scribble ? const TextStyle(fontSize: 32) : null)),
        IconButton(
          key: const ValueKey('themed-picker-input'),
          tooltip: _manual
              ? labels.calendarModeButtonLabel
              : labels.inputDateModeButtonLabel,
          icon: _calendarIcon(Theme.of(context),
              _manual ? Icons.calendar_month_outlined : Icons.edit_outlined,
              size: 24),
          onPressed: () {
            _saveInput();
            setState(() => _manual = !_manual);
          },
        ),
      ]),
      content: SizedBox(
        width: 360,
        child: _manual
            ? Form(
                key: _form,
                child: Theme(
                  data: scribble
                      ? theme.copyWith(
                          textTheme: theme.textTheme.copyWith(
                            bodyLarge: theme.textTheme.bodyLarge
                                ?.copyWith(fontSize: 24),
                          ),
                        )
                      : theme,
                  child: InputDatePickerFormField(
                    initialDate: _date,
                    firstDate: widget.first,
                    lastDate: widget.last,
                    autofocus: true,
                    onDateSaved: (day) => _date = day,
                  ),
                ),
              )
            : _ThemedDayPicker(
                date: _date,
                firstDate: widget.first,
                lastDate: widget.last,
                onChanged: (day) => setState(() => _date = day),
                entryEditor: true,
              ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(labels.cancelButtonLabel, style: editorText)),
        _BrightActionButton(
          onPressed: () {
            if (_saveInput()) Navigator.pop(context, _date);
          },
          child: Text(labels.okButtonLabel, style: editorText),
        ),
      ],
    );
  }
}
