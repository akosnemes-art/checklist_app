part of 'main.dart';

typedef _CalendarChoice = ({DateTime day, ChecklistProject? project});

class _ChecklistCalendar extends StatefulWidget {
  const _ChecklistCalendar({required this.projects});

  final List<ChecklistProject> projects;

  @override
  State<_ChecklistCalendar> createState() => _ChecklistCalendarState();
}

class _ChecklistCalendarState extends State<_ChecklistCalendar> {
  late final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  final _entries = <DateTime, List<ChecklistProject>>{};

  @override
  void initState() {
    super.initState();
    for (final project in widget.projects) {
      final day = project.calendarDay;
      if (day != null) (_entries[day] ??= []).add(project);
    }
  }

  Future<void> _openDay(DateTime day) async {
    final choice = await showDialog<_CalendarChoice>(
      context: context,
      builder: (_) =>
          _CalendarDayDialog(day: day, entries: _entries[day] ?? const []),
    );
    if (mounted && choice != null) Navigator.pop(context, choice);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final offset = DateUtils.firstDayOffset(_month.year, _month.month, labels);
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final rows = (days + offset + 6) ~/ 7;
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
                  const BackButton(),
                  Expanded(
                      child: AppText('calendar',
                          style: theme.textTheme.titleLarge)),
                  IconButton(
                    tooltip: labels.currentDateLabel,
                    icon: const Icon(Icons.today_outlined),
                    onPressed: () => setState(
                        () => _month = DateTime(_today.year, _today.month)),
                  ),
                ]),
                Row(children: [
                  IconButton(
                    tooltip: labels.previousMonthTooltip,
                    onPressed: () => setState(() =>
                        _month = DateUtils.addMonthsToMonthDate(_month, -1)),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                      child: Text(labels.formatMonthYear(_month),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall)),
                  IconButton(
                    tooltip: labels.nextMonthTooltip,
                    onPressed: () => setState(() =>
                        _month = DateUtils.addMonthsToMonthDate(_month, 1)),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                          child: Text(
                              labels.narrowWeekdays[
                                  (i + labels.firstDayOfWeekIndex) % 7],
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium)),
                  ]),
                ),
                Expanded(child: LayoutBuilder(builder: (context, size) {
                  final gap = theme.appearance == AppTheme.pastel ? 6.0 : 4.0;
                  final height = math.max(
                    MediaQuery.textScalerOf(context).scale(15) * 4 + 32,
                    (size.maxHeight - gap * (rows - 1)) / rows,
                  );
                  return GridView.builder(
                    key: ValueKey(_month),
                    padding: EdgeInsets.zero,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisExtent: height,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: gap,
                    ),
                    itemCount: offset + days,
                    itemBuilder: (context, index) {
                      if (index < offset) return const SizedBox.shrink();
                      final day = DateTime(
                          _month.year, _month.month, index - offset + 1);
                      return _CalendarCell(
                          day: day,
                          today: day == _today,
                          entries: _entries[day] ?? const [],
                          onPressed: () => _openDay(day));
                    },
                  );
                })),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

Color _calendarPriority(ThemeData theme, ChecklistProject project) =>
    _themedImportanceColor(theme, project.importance,
        isPastel: theme.appearance == AppTheme.pastel,
        isPencil: theme.appearance == AppTheme.pencil);

class _CalendarCell extends StatelessWidget {
  const _CalendarCell(
      {required this.day,
      required this.today,
      required this.entries,
      required this.onPressed});

  final DateTime day;
  final bool today;
  final List<ChecklistProject> entries;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = MaterialLocalizations.of(context);
    final side = BorderSide(
        color: today ? scheme.primary : scheme.outline.withValues(alpha: .5),
        width: today ? 2 : 1);
    final milk = theme.appearance == AppTheme.pastel;
    final milkRadius = _pastelRadius(theme, scale: 1.15);
    final shape = switch (theme.appearance) {
      AppTheme.cyberpunk => _cyberpunkBevel.copyWith(side: side),
      AppTheme.sv => _svControlFrame(theme)
          .copyWith(side: today ? side : _svControlFrame(theme).side),
      AppTheme.pastel => RoundedRectangleBorder(borderRadius: milkRadius),
      _ => RoundedRectangleBorder(side: side),
    };
    final panel = theme.custom(_ThemeColour.panel) ??
        (milk && today
            ? Color.lerp(_milkSurface, _pastelLavender, .28)!
            : scheme.surface);
    final colours = entries
        .map((p) => _calendarPriority(theme, p))
        .toSet()
        .take(3)
        .toList();
    return Semantics(
      label: [
        labels.formatFullDate(day),
        if (today) labels.currentDateLabel,
        ...entries.map((p) => p.name)
      ].join(', '),
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      child: _pastelPressable(
          theme,
          Material(
            color: milk ? Colors.transparent : panel,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('calendar-day-${day.year}-${day.month}-${day.day}'),
              customBorder: shape,
              onTap: onPressed,
              child: Stack(children: [
                Positioned.fill(
                    child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 7, 4, 12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(labels.formatDecimal(day.day),
                            maxLines: 1,
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight:
                                    today ? FontWeight.w900 : FontWeight.w600,
                                decoration:
                                    today ? TextDecoration.underline : null)),
                        if (entries.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          for (final entry in entries.take(2))
                            Flexible(
                              child: Text(entry.name,
                                  maxLines: entries.length == 1 ? 4 : 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall),
                            ),
                          if (entries.length > 2)
                            Text('+${labels.formatDecimal(entries.length - 2)}',
                                maxLines: 1, style: theme.textTheme.labelSmall),
                        ],
                      ]),
                )),
                if (colours.isNotEmpty)
                  Positioned(
                      left: milk ? 5 : 1,
                      bottom: milk ? 5 : 1,
                      child: Row(children: [
                        for (final colour in colours)
                          if (milk)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: ColoredBox(
                                  color: colour,
                                  child: const SizedBox(width: 12, height: 6)),
                            )
                          else
                            ColoredBox(
                                color: colour,
                                child: const SizedBox(width: 12, height: 6)),
                      ])),
              ]),
            ),
          ),
          colour: panel,
          radius: milkRadius),
    );
  }
}

class _CalendarDayDialog extends StatefulWidget {
  const _CalendarDayDialog({required this.day, required this.entries});

  final DateTime day;
  final List<ChecklistProject> entries;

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
      content: project == null
          ? null
          : SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entries.length > 1)
                    DropdownButton<int>(
                      key: const ValueKey('calendar-entry-picker'),
                      isExpanded: true,
                      value: _selected,
                      onChanged: (index) {
                        if (index != null) setState(() => _selected = index);
                      },
                      items: [
                        for (var i = 0; i < entries.length; i++)
                          DropdownMenuItem(
                              value: i,
                              child: Text(entries[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                      ],
                    )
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
                    if (project.reminderAt case final time?) ...[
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
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                      checked: task.isDone,
                                      child: Icon(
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
              )),
      actions: [
        TextButton(
            onPressed: () =>
                Navigator.pop(context, (day: widget.day, project: null)),
            child: const AppText('new entry')),
        if (project != null)
          FilledButton(
              onPressed: () =>
                  Navigator.pop(context, (day: widget.day, project: project)),
              child: const AppText('open it')),
      ],
    );
  }
}
