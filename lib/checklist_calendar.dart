part of 'main.dart';

typedef _CalendarChoice = ({DateTime day, ChecklistProject? project});

enum _CalendarView {
  week('week'),
  month('month'),
  year('years');

  const _CalendarView(this.label);
  final String label;
}

enum _CalendarMenuAction { export, import, weekNumbers }

class _CalendarItems {
  final entries = <ChecklistProject>[];
  final reminders = <ChecklistProject>[];
  final scheduled = <CalendarEntry>[];

  Iterable<ChecklistProject> get all => {...entries, ...reminders};

  void addTo(_CalendarItems period) {
    period.entries.addAll(entries);
    period.reminders.addAll(reminders);
  }
}

class _ChecklistCalendar extends StatefulWidget {
  const _ChecklistCalendar({
    required this.projects,
    required this.entries,
    required this.initialView,
    required this.initialDate,
    required this.initialYearMonths,
    required this.showWeekNumbers,
    required this.onPositionChanged,
    required this.onImportProjects,
    required this.saveEntries,
    required this.store,
  });

  final List<ChecklistProject> projects;
  final List<CalendarEntry> entries;
  final _CalendarView initialView;
  final DateTime? initialDate;
  final bool initialYearMonths;
  final bool showWeekNumbers;
  final void Function(_CalendarView, DateTime, bool) onPositionChanged;
  final Future<void> Function(List<ChecklistProject>) onImportProjects;
  final Future<void> Function(List<CalendarEntry>) saveEntries;
  final LocalStore store;

  @override
  State<_ChecklistCalendar> createState() => _ChecklistCalendarState();
}

class _ChecklistCalendarState extends State<_ChecklistCalendar> {
  static const _yearsPerPage = 12;
  static final _firstDate = DateTime(1);
  static final _lastDate = DateTime(9999, 12, 31);
  late DateTime _today = DateUtils.dateOnly(DateTime.now());
  Timer? _todayTimer;
  late DateTime _anchor = widget.initialDate ?? _today;
  DateTime? _selectedDay;
  late _CalendarView _view = widget.initialView;
  late bool _pickingYearMonths =
      _view == _CalendarView.year && widget.initialYearMonths;
  late final _entryList = ValueNotifier(widget.entries);
  List<CalendarEntry> get _entries => _entryList.value;
  bool _busy = false;
  PageController? _pages;
  late bool _showWeekNumbers = widget.showWeekNumbers;
  late int _anchorWeekday;
  final _days = <DateTime, _CalendarItems>{};
  final _months = <DateTime, _CalendarItems>{};

  @override
  void initState() {
    super.initState();
    _resetPages();
    _indexProjects();
    _watchToday();
  }

  void _watchToday() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _todayTimer = Timer(tomorrow.difference(now), () {
      setState(() => _today = DateUtils.dateOnly(DateTime.now()));
      _watchToday();
    });
  }

  @override
  void dispose() {
    _pages?.dispose();
    _todayTimer?.cancel();
    _entryList.dispose();
    super.dispose();
  }

  void _indexProjects() {
    _days.clear();
    _months.clear();
    for (final project in widget.projects) {
      if (project.calendarDay case final day?) {
        (_days[day] ??= _CalendarItems()).entries.add(project);
      }
      if (project.reminderDay case final day?) {
        (_days[day] ??= _CalendarItems()).reminders.add(project);
      }
    }
    for (final entry in _days.entries) {
      final month = DateTime(entry.key.year, entry.key.month);
      entry.value.addTo(_months[month] ??= _CalendarItems());
    }
  }

  _CalendarItems? _items(DateTime first, {DateTime? end}) {
    final scheduled =
        _entries.where((entry) => entry.overlaps(first, end ?? first));
    final checklists = end == null ? _days[first] : _months[first];
    if (checklists == null && scheduled.isEmpty) return null;
    final items = _CalendarItems()..scheduled.addAll(scheduled);
    checklists?.addTo(items);
    return items;
  }

  void _selectDay(DateTime day) {
    setState(() {
      _anchor = day;
      _anchorWeekday = day.weekday - DateTime.monday;
      _selectedDay = day;
    });
    _rememberPosition();
  }

  Future<void> _openDay(DateTime day) async {
    _selectDay(day);
    final items = _items(day);
    final projects = items?.all.toSet() ?? const <ChecklistProject>{};
    final result = await showDialog<_CalendarChoice>(
      context: context,
      builder: (_) => ValueListenableBuilder(
        valueListenable: _entryList,
        builder: (context, entries, _) => _CalendarDayDialog(
          day: day,
          entries: widget.projects.where(projects.contains).toList(),
          scheduled:
              entries.where((entry) => entry.overlaps(day, day)).toList(),
          onAdd: () => _editEntry(day),
          onEdit: (entry) => _editEntry(day, entry: entry),
        ),
      ),
    );
    if (mounted && result != null) Navigator.pop(context, result);
  }

  Future<void> _editEntry(DateTime day, {CalendarEntry? entry}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final palette = await widget.store.loadCalendarPalette();
      if (!mounted) return;
      final result = await showDialog<_CalendarEdit>(
        context: context,
        builder: (_) =>
            _CalendarEntryDialog(day: day, entry: entry, palette: palette),
      );
      if (result == null || !mounted) return;
      final updated = [
        for (final item in _entries)
          if (item.id != entry?.id) item,
        if (result.entry case final saved?) saved,
      ];
      await widget.saveEntries(updated);
      if (mounted) setState(() => _entryList.value = updated);
      if (result.palette case final palette?) {
        await widget.store.saveCalendarPalette(palette);
      }
    } catch (_) {
      if (mounted) _message('Could not save calendar entry.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: AppText(text)));

  Future<void> _selectMenuAction(_CalendarMenuAction action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      switch (action) {
        case _CalendarMenuAction.weekNumbers:
          final enabled = !_showWeekNumbers;
          await widget.store.saveCalendarWeekNumbers(enabled);
          if (mounted) setState(() => _showWeekNumbers = enabled);
        case _CalendarMenuAction.export:
          final destination = await FilePicker.saveFile(
            fileName: 'checklist-calendar-${calendarDateText(_today)}.json',
            bytes: CalendarBackup(_entries, widget.projects).encode(),
            mimeType: 'application/json',
            dialogTitle: localizeText(context, 'export calendar'),
          );
          if (mounted && destination != null) _message('Calendar exported.');
        case _CalendarMenuAction.import:
          final file = await FilePicker.pickFile(
            type: FileType.custom,
            allowedExtensions: const ['json'],
            dialogTitle: localizeText(context, 'import calendar'),
          );
          if (file == null || !mounted) return;
          final backup = CalendarBackup.decode(await file.readAsBytes());
          if (!mounted) return;
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => _popupAlert(
              context,
              title: const AppText('import calendar'),
              content: const AppText(
                  'Add calendar entries and scheduled checklists from this file? Existing items will be kept.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const AppText('cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const AppText('import'),
                ),
              ],
            ),
          );
          if (confirm != true || !mounted) return;
          final projectIds =
              widget.projects.map((project) => project.id).toSet();
          final addedProjects = backup.projects
              .where((project) => !projectIds.contains(project.id))
              .toList();
          if (addedProjects.isNotEmpty) {
            await widget.onImportProjects(addedProjects);
            if (mounted) setState(_indexProjects);
          }
          final entryIds = _entries.map((entry) => entry.id).toSet();
          final updated = [
            ..._entries,
            ...backup.entries.where((entry) => !entryIds.contains(entry.id)),
          ];
          if (updated.length != _entries.length) {
            await widget.saveEntries(updated);
            if (mounted) setState(() => _entryList.value = updated);
          }
          if (mounted) _message('Calendar imported.');
      }
    } catch (_) {
      if (mounted) {
        _message(switch (action) {
          _CalendarMenuAction.import => 'Could not import calendar.',
          _CalendarMenuAction.export => 'Could not export calendar.',
          _CalendarMenuAction.weekNumbers =>
            'Could not save calendar settings.',
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  int _daysBetween(DateTime first, DateTime last) =>
      DateTime.utc(last.year, last.month, last.day)
          .difference(DateTime.utc(first.year, first.month, first.day))
          .inDays;

  DateTime get _firstWeek => calendarWeekStart(_firstDate);

  int _pageFor(DateTime date) => switch (_view) {
        _CalendarView.week => _daysBetween(_firstWeek, date) ~/ 7,
        _CalendarView.month => (date.year - 1) * 12 + date.month - 1,
        _CalendarView.year =>
          (date.year - 1) ~/ (_pickingYearMonths ? 1 : _yearsPerPage),
      };

  DateTime _dateFor(int page) => switch (_view) {
        _CalendarView.week =>
          DateUtils.addDaysToDate(_firstWeek, page * 7 + _anchorWeekday),
        _CalendarView.month => DateTime(page ~/ 12 + 1, page % 12 + 1),
        _CalendarView.year =>
          DateTime(page * (_pickingYearMonths ? 1 : _yearsPerPage) + 1),
      };

  void _resetPages() {
    final oldPages = _pages;
    _anchorWeekday = _anchor.weekday - DateTime.monday;
    _pages = PageController(initialPage: _pageFor(_anchor), keepPage: false);
    if (oldPages != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => oldPages.dispose());
    }
  }

  void _showPeriod(_CalendarView view, DateTime date,
      {bool yearMonths = false}) {
    setState(() {
      _view = view;
      _anchor = date;
      _pickingYearMonths = yearMonths;
      _resetPages();
    });
    _rememberPosition();
  }

  void _rememberPosition() =>
      widget.onPositionChanged(_view, _anchor, _pickingYearMonths);

  void _goToPage(int direction) {
    final pages = _pages!;
    final target =
        (_pageFor(_anchor) + direction).clamp(0, _pageFor(_lastDate));
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(target);
    } else {
      pages.animateToPage(target,
          duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
    }
  }

  String _heading(MaterialLocalizations labels) => switch (_view) {
        _CalendarView.month => labels.formatMonthYear(_anchor),
        _CalendarView.week => _weekHeading(labels),
        _CalendarView.year => _pickingYearMonths
            ? labels.formatYear(_anchor)
            : '${labels.formatYear(_dateFor(_pageFor(_anchor)))}–${labels.formatYear(DateTime(math.min(9999, _dateFor(_pageFor(_anchor)).year + _yearsPerPage - 1)))}',
      };

  String _weekHeading(MaterialLocalizations labels) {
    final start = calendarWeekStart(_anchor);
    final end = DateUtils.addDaysToDate(start, 6);
    final range = '${labels.formatShortDate(start)} – '
        '${labels.formatShortDate(end.isAfter(_lastDate) ? _lastDate : end)}';
    return _showWeekNumbers
        ? '${_calendarWeekLabel(context, start)} · $range'
        : range;
  }

  Widget _periodGrid(BuildContext context, int index) {
    final labels = MaterialLocalizations.of(context);
    final period = _dateFor(index);
    final monthName =
        DateFormat.MMMM(Localizations.localeOf(context).toString());
    if (_view == _CalendarView.week) {
      return _weekBreakdown(calendarWeekStart(period));
    }

    if (_view == _CalendarView.month) {
      final offset = period.weekday - DateTime.monday;
      final dates = [
        for (var i = 0; i < offset; i++) null,
        for (var i = 1;
            i <= DateUtils.getDaysInMonth(period.year, period.month);
            i++)
          DateTime(period.year, period.month, i),
      ];
      final validDates = dates
          .map((date) => date != null &&
                  !date.isBefore(_firstDate) &&
                  !date.isAfter(_lastDate)
              ? date
              : null)
          .toList();
      final firstDate = validDates.firstWhere((date) => date != null)!;
      final lastDate = validDates.lastWhere((date) => date != null)!;
      final ranges = _entries
          .where((entry) =>
              entry.start != entry.end && entry.overlaps(firstDate, lastDate))
          .toList()
        ..sort((a, b) {
          final start = a.start.compareTo(b.start);
          if (start != 0) return start;
          final end = b.end.compareTo(a.end);
          return end == 0 ? a.id.compareTo(b.id) : end;
        });
      final rows = <List<_CalendarRangeSegment>>[];
      final cells = <Widget>[];
      for (var i = 0; i < validDates.length; i += 7) {
        final week = validDates.skip(i).take(7).toList();
        final segments = _calendarRangeSegments(week, ranges);
        rows.add(segments);
        final lanes = segments.fold(
            0, (count, segment) => math.max(count, segment.lane + 1));
        for (final date in week) {
          cells.add(date == null
              ? const SizedBox.shrink()
              : _CalendarCell(
                  day: date,
                  today: date == _today,
                  selected: date == _selectedDay,
                  items: _items(date),
                  rangeLanes: lanes,
                  showWeekNumbers: _showWeekNumbers,
                  onPressed: () => _openDay(date),
                ));
        }
      }
      return _CalendarGrid(
        columns: 7,
        gap: Theme.of(context).appearance == AppTheme.pastel ? 6 : 4,
        cells: cells,
        ranges: rows,
        onEditRange: (entry) => _editEntry(entry.start, entry: entry),
      );
    }

    Widget month(int number) {
      final first = DateTime(period.year, number);
      return _CalendarPeriodTile(
        key: ValueKey('calendar-month-${period.year}-$number'),
        label: monthName.format(first),
        items: _items(first, end: DateTime(period.year, number + 1, 0)),
        onTap: () => _showPeriod(
            _CalendarView.month,
            period.year == _today.year && number == _today.month
                ? _today
                : first),
      );
    }

    final cells = [
      if (_pickingYearMonths)
        for (var i = 1; i <= 12; i++) month(i)
      else
        for (var i = 0; i < _yearsPerPage && period.year + i <= 9999; i++)
          _CalendarPeriodTile(
            key: ValueKey('calendar-year-${period.year + i}'),
            label: labels.formatYear(DateTime(period.year + i)),
            onTap: () => _showPeriod(
                _CalendarView.year, DateTime(period.year + i),
                yearMonths: true),
          ),
    ];

    return _CalendarGrid(
      columns: 3,
      gap: Theme.of(context).appearance == AppTheme.pastel ? 6 : 4,
      cells: cells,
    );
  }

  Widget _weekBreakdown(DateTime start) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final days = [
      for (var offset = 0; offset < 7; offset++)
        DateUtils.addDaysToDate(start, offset),
    ].where((day) => !day.isBefore(_firstDate) && !day.isAfter(_lastDate));
    final gap = theme.appearance == AppTheme.pastel ? 6.0 : 4.0;
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        key: ValueKey('calendar-week-${calendarDateText(start)}'),
        padding: EdgeInsets.zero,
        children: [
          for (final day in days)
            Padding(
              padding: EdgeInsets.only(bottom: day == days.last ? 0 : gap),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      math.max(50, (constraints.maxHeight - gap * 6) / 7),
                ),
                child: _CalendarTile(
                  key: _calendarDayKey(day),
                  today: day == _today,
                  selected: day == _selectedDay,
                  onTap: () => _openDay(day),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                labels.formatFullDate(day),
                                key: day == _today
                                    ? const ValueKey('calendar-today-badge')
                                    : null,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: day == _today &&
                                          theme.appearance == AppTheme.cyberpunk
                                      ? _brandYellow
                                      : null,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (_showWeekNumbers)
                              SizedBox(
                                  width: 18,
                                  child: _calendarWeekBadge(context, day)),
                          ],
                        ),
                        if (_items(day) case final items?) ...[
                          for (final entry in items.scheduled)
                            _CalendarWeekEntry(
                              entry: entry,
                              day: day,
                              onTap: () {
                                _selectDay(day);
                                _editEntry(day, entry: entry);
                              },
                            ),
                          for (final project in items.all.toSet())
                            Text(project.name,
                                style: theme.textTheme.bodyMedium),
                          _CalendarMarkers(items),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cyberpunk = theme.appearance == AppTheme.cyberpunk;
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final weekdayName = DateFormat.E(locale);
    final weekdayStart = calendarWeekStart(_anchor);
    final heading = _heading(material);
    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      color: cyberpunk ? _cyberpunkCalendarEdge(theme) : null,
      fontStyle: cyberpunk ? FontStyle.italic : null,
      fontWeight: cyberpunk ? FontWeight.w800 : null,
    );
    final monthView = _view == _CalendarView.month;
    final weekView = _view == _CalendarView.week;
    final dayLabels = [
      for (var i = 0; i < 7; i++)
        weekdayName.format(DateUtils.addDaysToDate(weekdayStart, i)),
    ];
    final pages = _pages!;

    final metal = theme.metalPalette;
    return Scaffold(
      key: const ValueKey('calendar-workspace'),
      body: DecoratedBox(
        decoration: metal == null
            ? const BoxDecoration()
            : _metalBackdrop(metal,
                notesActive: false,
                background: theme.custom(_ThemeColour.background),
                sidebar: theme.custom(_ThemeColour.sidebar)),
        child: _AppearanceBackdrop(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
              child: Column(children: [
                Row(children: [
                  _calendarNavigationButton(
                    context,
                    icon: Icons.arrow_back_rounded,
                    compactMilkFace: true,
                    tooltip: material.backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(cyberpunk ? heading.toUpperCase() : heading,
                          key: const ValueKey('calendar-period'),
                          semanticsLabel: heading,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle),
                    ),
                  ),
                  _calendarHeaderFrame(
                    theme,
                    _AppPopupMenuButton<int>(
                      key: const ValueKey('calendar-view-button'),
                      tooltip: localizeText(context, 'calendar view'),
                      popUpAnimationStyle: _cyberpunkMenuMotion(context),
                      padding: EdgeInsets.zero,
                      onSelected: (index) {
                        if (index < 0) {
                          _showPeriod(_view, _today,
                              yearMonths: _pickingYearMonths);
                        } else {
                          final selected = _CalendarView.values[index];
                          _showPeriod(selected, _anchor);
                        }
                      },
                      itemBuilder: _cyberpunkMenuBuilder((_) => [
                            for (final view in _CalendarView.values)
                              _appCheckedMenuItem(context,
                                  key: ValueKey('calendar-view-${view.name}'),
                                  value: view.index,
                                  checked: view == _view,
                                  child: AppText(view.label)),
                            const PopupMenuDivider(),
                            PopupMenuItem(
                                value: -1,
                                child: Text(material.currentDateLabel)),
                          ]),
                      child: Center(
                        child:
                            _calendarIcon(theme, Icons.calendar_month_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  _calendarHeaderFrame(
                    theme,
                    _SettingsMenu<_CalendarMenuAction>(
                      iconKey: const ValueKey('calendar-view-settings'),
                      dimension: _calendarButtonSize,
                      iconSize: _calendarIconSize,
                      colour: _calendarIconColour(theme),
                      showPastelFace: false,
                      tooltip: localizeText(context, 'calendar settings'),
                      onSelected: _selectMenuAction,
                      itemBuilder: (context) => [
                        _appCheckedMenuItem(
                          context,
                          key: const ValueKey('calendar-week-numbers'),
                          value: _CalendarMenuAction.weekNumbers,
                          checked: _showWeekNumbers,
                          child: const AppText('week numbers'),
                        ),
                        const PopupMenuItem(
                          key: ValueKey('calendar-export'),
                          value: _CalendarMenuAction.export,
                          child: AppText('export calendar'),
                        ),
                        const PopupMenuItem(
                          key: ValueKey('calendar-import'),
                          value: _CalendarMenuAction.import,
                          child: AppText('import calendar'),
                        ),
                      ],
                    ),
                    compactMilkFace: true,
                  ),
                ]),
                if (cyberpunk)
                  Divider(
                      height: 9, color: _cyberpunkRed.withValues(alpha: .5)),
                Row(children: [
                  _calendarNavigationButton(
                    context,
                    tooltip: monthView
                        ? material.previousMonthTooltip
                        : localizeText(context,
                            weekView ? 'previous week' : 'previous year'),
                    onPressed: () => _goToPage(-1),
                    icon: Icons.chevron_left,
                  ),
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        height: _calendarButtonSize,
                        child: TextButton.icon(
                          key: const ValueKey('calendar-add-entry'),
                          onPressed: _busy ? null : () => _editEntry(_anchor),
                          icon: _calendarIcon(theme, Icons.add_rounded),
                          label: const AppText('add task or event'),
                        ),
                      ),
                    ),
                  ),
                  _calendarNavigationButton(
                    context,
                    tooltip: monthView
                        ? material.nextMonthTooltip
                        : localizeText(
                            context, weekView ? 'next week' : 'next year'),
                    onPressed: () => _goToPage(1),
                    icon: Icons.chevron_right,
                  ),
                ]),
                if (monthView)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Text(
                            cyberpunk
                                ? dayLabels[i].toUpperCase()
                                : material
                                    .narrowWeekdays[(i + DateTime.monday) % 7],
                            semanticsLabel: dayLabels[i],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                    ]),
                  ),
                Expanded(
                  child: _cyberpunkPanelGrain(
                    context,
                    SizedBox.expand(
                      key: const ValueKey('calendar-period-gesture'),
                      child: PageView.builder(
                        key: ObjectKey(pages),
                        controller: pages,
                        itemCount: _pageFor(_lastDate) + 1,
                        onPageChanged: (index) {
                          if (pages != _pages) return;
                          final date = _dateFor(index);
                          setState(() => _anchor = date.isBefore(_firstDate)
                              ? _firstDate
                              : date.isAfter(_lastDate)
                                  ? _lastDate
                                  : date);
                          _rememberPosition();
                        },
                        itemBuilder: _periodGrid,
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

const _calendarButtonSize = 44.0;
const _calendarIconSize = 21.0;

Color? _calendarIconColour(ThemeData theme) => switch (theme.appearance) {
      AppTheme.pixel => theme.colorScheme.primary,
      AppTheme.sv => _svControlInk(theme),
      _ => null,
    };

Widget _calendarIcon(
  ThemeData theme,
  IconData icon, {
  double size = _calendarIconSize,
  bool active = false,
}) {
  final colour = _calendarIconColour(theme);
  return _AppIcon(
    icon,
    size: size,
    color: colour,
    active: active,
    shadows: theme.appearance == AppTheme.pixel
        ? [Shadow(color: colour!, blurRadius: 5)]
        : null,
  );
}

Widget _calendarNavigationButton(
  BuildContext context, {
  required IconData icon,
  required String tooltip,
  required VoidCallback onPressed,
  bool compactMilkFace = false,
}) {
  final theme = Theme.of(context);
  return _calendarHeaderFrame(
    theme,
    Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: _IconPressScope(
          child: InkWell(
            onTap: onPressed,
            child: Center(child: _calendarIcon(theme, icon)),
          ),
        ),
      ),
    ),
    compactMilkFace: compactMilkFace,
  );
}

Widget _calendarHeaderFrame(ThemeData theme, Widget child,
    {bool compactMilkFace = false}) {
  if (theme.appearance == AppTheme.pastel) {
    final scale = compactMilkFace ? 2 / 3 : 1.0;
    return SizedBox.square(
      dimension: _calendarButtonSize,
      child: Stack(
        key: const ValueKey('calendar-control-frame'),
        fit: StackFit.expand,
        children: [
          Center(
            child: SizedBox.square(
              key: const ValueKey('calendar-milk-control-face'),
              dimension: _calendarButtonSize * scale,
              child: _PastelPressFace(
                radius: _pastelRadius(theme, scale: scale),
                colour: theme.custom(_ThemeColour.panel) ?? _milkSurface,
                pressed: false,
                child: const SizedBox.expand(),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
  final shape = switch (theme.appearance) {
    AppTheme.cyberpunk => _cyberpunkCalendarBevel.copyWith(
        side: BorderSide(color: _cyberpunkCalendarEdge(theme))),
    AppTheme.sv => _svControlFrame(theme),
    _ => _copperFrame(
        theme,
        RoundedRectangleBorder(
            side: BorderSide(color: theme.colorScheme.outline))),
  };
  return SizedBox.square(
    dimension: _calendarButtonSize,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.appearance == AppTheme.sv ? _svControlFace(theme) : null,
        shape: shape,
      ),
      child: child,
    ),
  );
}

ButtonStyle? _calendarCreationStyle(ThemeData theme) {
  if (theme.appearance == AppTheme.pastel) return null;
  final wood = theme.appearance == AppTheme.sv;
  return TextButton.styleFrom(
    backgroundColor:
        wood ? _svControlFace(theme) : theme.colorScheme.surfaceContainerHigh,
    foregroundColor: wood ? _svControlInk(theme) : null,
    shadowColor: theme.colorScheme.shadow.withValues(alpha: .42),
    surfaceTintColor: Colors.transparent,
    elevation: 1.5,
  );
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.columns,
    required this.gap,
    required this.cells,
    this.ranges = const [],
    this.onEditRange,
  });

  final int columns;
  final double gap;
  final List<Widget> cells;
  final List<List<_CalendarRangeSegment>> ranges;
  final ValueChanged<CalendarEntry>? onEditRange;

  Widget _row(int index) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var col = 0; col < columns; col++) ...[
          if (col > 0) SizedBox(width: gap),
          Expanded(
            child: index * columns + col < cells.length
                ? cells[index * columns + col]
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
    if (ranges.isEmpty || ranges[index].isEmpty) return row;
    return _CalendarRangeRow(
      segments: ranges[index],
      gap: gap,
      onEdit: onEditRange!,
      child: row,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var row = 0; row * columns < cells.length; row++) ...[
            if (row > 0) SizedBox(height: gap),
            Expanded(child: _row(row)),
          ],
        ],
      );
}

Color _cyberpunkCalendarEdge(ThemeData theme) =>
    theme.custom(_ThemeColour.borders) ?? _brandYellow;

const _cyberpunkCalendarBevel = BeveledRectangleBorder(
  borderRadius: BorderRadius.only(
    topLeft: Radius.circular(7),
    bottomRight: Radius.circular(13),
  ),
);

Key _calendarDayKey(DateTime day) =>
    ValueKey('calendar-day-${day.year}-${day.month}-${day.day}');

String _calendarWeekLabel(BuildContext context, DateTime date) => localizeText(
      context,
      'week {number}',
      {
        'number': MaterialLocalizations.of(context)
            .formatDecimal(calendarWeekNumber(date))
      },
    );

Widget _calendarWeekBadge(BuildContext context, DateTime date,
    {bool reminder = false}) {
  final theme = Theme.of(context);
  return FittedBox(
    fit: BoxFit.scaleDown,
    alignment: reminder ? Alignment.centerLeft : AlignmentDirectional.topEnd,
    child: Text(
      MaterialLocalizations.of(context).formatDecimal(calendarWeekNumber(date)),
      key: ValueKey(
          '${reminder ? 'reminder' : 'calendar'}-week-number-${calendarDateText(date)}'),
      semanticsLabel: _calendarWeekLabel(context, date),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.primary,
        fontSize: reminder ? 11 : 9,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

String? _calendarEntryTime(
    BuildContext context, CalendarEntry entry, DateTime day) {
  final minutes = entry.minuteOfDay;
  return minutes == null || day != entry.start
      ? null
      : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
}

Widget _calendarSelectionWall(BuildContext context, Widget child) => Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              key: const ValueKey('calendar-selected-laser-wall'),
              opacity: .15,
              child: CustomPaint(
                painter: _CalendarLaserWall(
                  MediaQuery.disableAnimationsOf(context)
                      ? _CyberpunkFrameScope.still
                      : _CyberpunkFrameScope.of(context),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );

class _CalendarLaserWall extends CustomPainter {
  _CalendarLaserWall(this.frame) : super(repaint: frame);

  final ValueListenable<int> frame;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final paint = Paint()..color = _cyberpunkRed;
    canvas.drawRect(bounds, paint);
    final shift = (frame.value % 36) / 3;
    canvas.save();
    canvas.clipRect(bounds);
    paint
      ..color = const Color(0xFFFFC1C1)
      ..strokeWidth = 1;
    for (var y = shift - 12; y < size.height + 8; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 6), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CalendarLaserWall oldDelegate) =>
      oldDelegate.frame != frame;
}

class _CalendarWeekEntry extends StatelessWidget {
  const _CalendarWeekEntry(
      {required this.entry, required this.day, required this.onTap});

  final CalendarEntry entry;
  final DateTime day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: ValueKey('calendar-week-entry-${entry.id}-${calendarDateText(day)}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 7),
              child: ColoredBox(
                color: _calendarEntryColour(theme, entry),
                child: const SizedBox(width: 3, height: 15),
              ),
            ),
            if (_calendarEntryTime(context, entry, day) case final time?) ...[
              Text(time, style: theme.textTheme.labelMedium),
              const SizedBox(width: 7),
            ],
            Expanded(
                child: Text(entry.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration:
                          entry.completed ? TextDecoration.lineThrough : null,
                    ))),
          ],
        ),
      ),
    );
  }
}

Color _calendarPriority(ThemeData theme, ChecklistProject project) =>
    _themedImportanceColor(theme, project.importance,
        isPastel: theme.appearance == AppTheme.pastel,
        isPencil: theme.appearance == AppTheme.pencil);

class _CalendarTile extends StatelessWidget {
  const _CalendarTile({
    super.key,
    required this.onTap,
    required this.child,
    this.today = false,
    this.selected = false,
    this.label,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool today;
  final bool selected;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cyberpunk = theme.appearance == AppTheme.cyberpunk;
    final milk = theme.appearance == AppTheme.pastel;
    final milkRadius = _pastelRadius(theme, scale: 1.15);
    final selection = switch (theme.appearance) {
      AppTheme.cyberpunk => _cyberpunkRed,
      AppTheme.pastel => _pastelLavender,
      _ => scheme.secondary,
    };
    final side = BorderSide(
      color: selected
          ? selection
          : cyberpunk
              ? (today ? _brandYellow : _cyberpunkCalendarEdge(theme))
              : today
                  ? scheme.primary
                  : scheme.outline.withValues(alpha: .5),
      width: cyberpunk
          ? (today || selected ? 1.25 : 1)
          : today || selected
              ? 2
              : 1,
    );
    final shape = switch (theme.appearance) {
      AppTheme.cyberpunk => _cyberpunkCalendarBevel.copyWith(side: side),
      AppTheme.sv => _svControlFrame(theme).copyWith(
          side: today || selected ? side : _svControlFrame(theme).side),
      AppTheme.pastel => RoundedRectangleBorder(borderRadius: milkRadius),
      _ => _copperFrame(theme, RoundedRectangleBorder(side: side)),
    };
    final panel = theme.custom(_ThemeColour.panel) ??
        (milk && today
            ? Color.lerp(_milkSurface, _pastelLavender, .28)!
            : scheme.surface);
    final surface = selected && !cyberpunk
        ? Color.alphaBlend(selection.withValues(alpha: .25), panel)
        : panel;
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: label != null,
      child: _pastelPressable(
        theme,
        Material(
          color: milk ? Colors.transparent : surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: selected && cyberpunk
                ? _calendarSelectionWall(context, child)
                : child,
          ),
        ),
        colour: surface,
        radius: milkRadius,
      ),
    );
  }
}

class _CalendarMarkers extends StatelessWidget {
  const _CalendarMarkers(this.items);

  final _CalendarItems? items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = items;
    if (colours == null) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (projects, reminder) in [
            (colours.entries, false),
            (colours.reminders, true),
          ])
            for (final colour in projects
                .map((project) => _calendarPriority(theme, project))
                .toSet())
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: DecoratedBox(
                  key: ValueKey(reminder
                      ? 'calendar-reminder-marker'
                      : 'calendar-entry-marker'),
                  decoration: BoxDecoration(
                    color: colour,
                    shape: reminder ? BoxShape.rectangle : BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 6),
                ),
              ),
          for (final (kind, colour) in colours.scheduled
              .map((entry) => (entry.kind, _calendarEntryColour(theme, entry)))
              .toSet())
            Padding(
              padding: const EdgeInsets.only(right: 3),
              child: DecoratedBox(
                key: ValueKey('calendar-${kind.name}-marker'),
                decoration: BoxDecoration(
                  color: colour,
                ),
                child: const SizedBox(width: 10, height: 4),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.items,
    required this.onPressed,
    required this.rangeLanes,
    required this.showWeekNumbers,
  });

  final DateTime day;
  final bool today;
  final bool selected;
  final _CalendarItems? items;
  final VoidCallback onPressed;
  final int rangeLanes;
  final bool showWeekNumbers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final scheduled = items?.scheduled ?? const <CalendarEntry>[];
    final titles = [
      for (final entry in scheduled)
        if (entry.start == entry.end)
          (title: entry.title, done: entry.completed),
      for (final project in items?.all ?? const <ChecklistProject>[])
        (title: project.name, done: false),
    ];
    final todayInk = theme.appearance == AppTheme.cyberpunk
        ? _brandYellow
        : theme.colorScheme.primary;
    final outlinedToday =
        today && selected && theme.appearance == AppTheme.cyberpunk;
    return _CalendarTile(
      key: _calendarDayKey(day),
      today: today,
      selected: selected,
      onTap: onPressed,
      label: [
        labels.formatFullDate(day),
        if (showWeekNumbers) _calendarWeekLabel(context, day),
        if (today) labels.currentDateLabel,
        ...scheduled
            .where((entry) => entry.start != entry.end)
            .map((entry) => entry.title),
        ...titles.map((item) => item.title),
        if (items?.reminders.isNotEmpty ?? false)
          localizeText(context, 'reminder'),
      ].join(', '),
      child: LayoutBuilder(builder: (context, size) {
        final bandSpace =
            _calendarLaneHeight(size.maxHeight, rangeLanes) * rangeLanes;
        final enoughSpace = size.maxHeight - bandSpace >= 48;
        final showMarkers = items != null && size.maxHeight >= 24;
        return Padding(
          padding: EdgeInsets.fromLTRB(5, enoughSpace ? 6 : 2, 5, 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: math.min(
                    26.0,
                    math.max(1,
                        size.maxHeight - bandSpace - (showMarkers ? 16 : 10))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: DecoratedBox(
                          key: today
                              ? const ValueKey('calendar-today-badge')
                              : null,
                          decoration: BoxDecoration(
                            color: today && !outlinedToday ? todayInk : null,
                            border: outlinedToday
                                ? Border.all(color: todayInk)
                                : null,
                            borderRadius: _pastelRadius(theme),
                          ),
                          child: Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: today ? 5 : 0),
                            child: Text(
                              labels.formatDecimal(day.day),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: outlinedToday
                                    ? todayInk
                                    : today
                                        ? _contrastingInk(todayInk)
                                        : null,
                                fontWeight: FontWeight.w700,
                                fontStyle:
                                    theme.appearance == AppTheme.cyberpunk
                                        ? FontStyle.italic
                                        : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (showWeekNumbers)
                      SizedBox(
                        width: math.min(
                            14.0, math.max(0.0, size.maxWidth - 10) * .4),
                        child: _calendarWeekBadge(context, day),
                      ),
                  ],
                ),
              ),
              if (enoughSpace && titles.isNotEmpty)
                Flexible(
                  fit: FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final entry in titles.take(2))
                        Flexible(
                          child: Text(
                            entry.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              decoration: entry.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      if (titles.length > 2 && size.maxHeight >= 74)
                        Flexible(
                          child: Text(
                            '+${labels.formatDecimal(titles.length - 2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                ),
              if (!enoughSpace || titles.isEmpty) const Spacer(),
              if (bandSpace > 0) SizedBox(height: bandSpace + 2),
              if (showMarkers) _CalendarMarkers(items),
            ],
          ),
        );
      }),
    );
  }
}

class _CalendarPeriodTile extends StatelessWidget {
  const _CalendarPeriodTile({
    super.key,
    required this.label,
    required this.onTap,
    this.items,
  });

  final String label;
  final VoidCallback onTap;
  final _CalendarItems? items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _CalendarTile(
      onTap: onTap,
      label: [
        label,
        if (items case final events?) ...[
          ...events.all.map((project) => project.name),
          ...events.scheduled.map((entry) => entry.title),
        ],
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: theme.textTheme.titleMedium),
                ),
              ),
            ),
            if (items != null) _CalendarMarkers(items),
          ],
        ),
      ),
    );
  }
}

class _CalendarDayDialog extends StatefulWidget {
  const _CalendarDayDialog({
    required this.day,
    required this.entries,
    required this.scheduled,
    required this.onAdd,
    required this.onEdit,
  });

  final DateTime day;
  final List<ChecklistProject> entries;
  final List<CalendarEntry> scheduled;
  final VoidCallback onAdd;
  final ValueChanged<CalendarEntry> onEdit;

  @override
  State<_CalendarDayDialog> createState() => _CalendarDayDialogState();
}

class _CalendarDayDialogState extends State<_CalendarDayDialog> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final entries = widget.entries;
    final project = entries.isEmpty ? null : entries[_selected];
    return _popupAlert(
      context,
      key: const ValueKey('calendar-day-popup'),
      scrollable: true,
      title: Text(labels.formatFullDate(widget.day)),
      content: project == null && widget.scheduled.isEmpty
          ? null
          : SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in widget.scheduled)
                    ListTile(
                      key: ValueKey('calendar-scheduled-${entry.id}'),
                      contentPadding: EdgeInsets.zero,
                      leading: _AppIcon(switch (entry.kind) {
                        CalendarEntryKind.task => entry.completed
                            ? Icons.check_box_outlined
                            : Icons.check_box_outline_blank,
                        CalendarEntryKind.event => Icons.event_outlined,
                      }),
                      title: Text(entry.title,
                          style: entry.completed
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough)
                              : null),
                      subtitle: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(entry.kind.name),
                          if (_calendarEntryTime(context, entry, widget.day)
                              case final time?)
                            Text(time),
                          if (entry.note.isNotEmpty) Text(entry.note),
                        ],
                      ),
                      onTap: () => widget.onEdit(entry),
                    ),
                  if (project != null) ...[
                    if (widget.scheduled.isNotEmpty) const Divider(),
                    if (entries.length > 1)
                      _AppDropdownGlyph(
                          builder: (icon, onTap) => DropdownButton<int>(
                                icon: icon,
                                onTap: onTap,
                                key: const ValueKey('calendar-entry-picker'),
                                isExpanded: true,
                                style: theme.appearance == AppTheme.sv
                                    ? _svMenuStyle(theme)
                                    : null,
                                value: _selected,
                                onChanged: (index) {
                                  if (index != null) {
                                    setState(() => _selected = index);
                                  }
                                },
                                items: [
                                  for (var i = 0; i < entries.length; i++)
                                    DropdownMenuItem(
                                        value: i,
                                        child: Text(entries[i].name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis)),
                                ],
                              ))
                    else
                      Text(project.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Row(children: [
                      ColoredBox(
                          color: _calendarPriority(theme, project),
                          child: const SizedBox(width: 10, height: 10)),
                      const SizedBox(width: 6),
                      AppText(_importanceLabel(project.importance),
                          style: theme.textTheme.labelMedium),
                      if (project.reminderAt case final time?
                          when project.reminderDay == widget.day) ...[
                        const SizedBox(width: 12),
                        Text(
                            TimeOfDay.fromDateTime(time.toLocal())
                                .format(context),
                            style: theme.textTheme.labelMedium),
                      ],
                    ]),
                    const Divider(),
                    if (project.tasks.isEmpty)
                      const AppText('your list starts here')
                    else
                      SizedBox(
                        height: math.min(
                            MediaQuery.sizeOf(context).height * .35,
                            project.tasks.length *
                                MediaQuery.textScalerOf(context).scale(48)),
                        child: ListView.builder(
                          key: ValueKey('calendar-tasks-${project.id}'),
                          primary: false,
                          itemCount: project.tasks.length,
                          itemBuilder: (context, index) {
                            final task = project.tasks[index];
                            return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                        checked: task.isDone,
                                        child: _AppIcon(
                                            task.isDone
                                                ? Icons.check_box_outlined
                                                : Icons.check_box_outline_blank,
                                            size: 18)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(task.text,
                                            style: TextStyle(
                                                decoration: task.isDone
                                                    ? TextDecoration.lineThrough
                                                    : null))),
                                  ],
                                ));
                          },
                        ),
                      ),
                  ],
                ],
              )),
      actions: [
        TextButton(
          key: const ValueKey('calendar-add-from-day'),
          style: _calendarCreationStyle(theme),
          onPressed: widget.onAdd,
          child: const AppText('add task or event'),
        ),
        TextButton(
          key: const ValueKey('calendar-add-checklist'),
          style: _calendarCreationStyle(theme),
          onPressed: () =>
              Navigator.pop(context, (day: widget.day, project: null)),
          child: const AppText('add new checklist'),
        ),
        if (project != null)
          FilledButton(
              onPressed: () =>
                  Navigator.pop(context, (day: widget.day, project: project)),
              child: const AppText('open it')),
      ],
    );
  }
}
