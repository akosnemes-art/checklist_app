part of 'main.dart';

class _CalendarEdit {
  const _CalendarEdit(this.entry, {this.palette});
  final CalendarEntry? entry;
  final List<int?>? palette;
}

class _CalendarEntryDialog extends StatefulWidget {
  const _CalendarEntryDialog(
      {required this.day, required this.palette, this.entry});

  final DateTime day;
  final List<int?> palette;
  final CalendarEntry? entry;

  @override
  State<_CalendarEntryDialog> createState() => _CalendarEntryDialogState();
}

class _CalendarEntryDialogState extends State<_CalendarEntryDialog> {
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _note = TextEditingController(text: widget.entry?.note);
  late CalendarEntryKind _kind = widget.entry?.kind ?? CalendarEntryKind.event;
  late DateTime _start = widget.entry?.start ?? widget.day;
  late DateTime _end = widget.entry?.end ?? widget.day;
  late bool _completed = widget.entry?.completed ?? false;
  late int? _colour = widget.entry?.colour;
  late TimeOfDay? _time = switch (widget.entry?.minuteOfDay) {
    final minutes? => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    null => null,
  };
  late bool _alarm = widget.entry?.alarmEnabled ?? false;
  bool _showAlarmError = false;
  List<int?>? _palette;

  Future<void> _chooseColour() async {
    final choice = await showDialog<_CalendarColourChoice>(
      context: context,
      builder: (_) => _CalendarColourDialog(
        palette: _palette ?? widget.palette,
        selected: _colour,
      ),
    );
    if (!mounted || choice == null) return;
    setState(() {
      _colour = choice.colour;
      _palette = choice.palette;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final first = start ? DateTime(1) : _start;
    final last = DateTime(9999, 12, 31);
    final initial = start ? _start : _end;
    final selected = _usesThemedDayPicker(Theme.of(context))
        ? await showDialog<DateTime>(
            context: context,
            builder: (_) =>
                _ThemedDateDialog(initial: initial, first: first, last: last),
          )
        : await showDatePicker(
            context: context,
            firstDate: first,
            lastDate: last,
            initialDate: initial,
            switchToInputEntryModeIcon: const _AppIcon(Icons.edit_outlined),
            switchToCalendarEntryModeIcon:
                const _AppIcon(Icons.calendar_month_outlined),
          );
    if (!mounted || selected == null) return;
    setState(() {
      _showAlarmError = false;
      if (start) {
        final sameDay = _start == _end;
        _start = selected;
        if (sameDay || _end.isBefore(selected)) _end = selected;
      } else {
        _end = selected;
      }
    });
  }

  Future<void> _pickTime({bool enableAlarm = false}) async {
    final chosen = await showDialog<TimeOfDay>(
      context: context,
      nested: true,
      builder: (context) => _animatedTimePicker(
        context,
        initialTime: _time ??
            TimeOfDay.fromDateTime(
                DateTime.now().add(const Duration(minutes: 5))),
        helpText: localizeText(context, 'set time'),
      ),
    );
    if (!mounted || chosen == null) return;
    setState(() {
      _time = chosen;
      if (enableAlarm) _alarm = true;
      _showAlarmError = false;
    });
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final time = _time;
    final entry = CalendarEntry(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      kind: _kind,
      start: _start,
      end: _end,
      completed: _kind == CalendarEntryKind.task && _completed,
      colour: _colour,
      minuteOfDay: time == null ? null : time.hour * 60 + time.minute,
      alarmEnabled: _alarm,
      note: _note.text.trim(),
    );
    final alarmAt = entry.alarmAt;
    if (alarmAt != null &&
        alarmAt != widget.entry?.alarmAt &&
        !alarmAt.isAfter(DateTime.now())) {
      setState(() => _showAlarmError = true);
      return;
    }
    Navigator.pop(
      context,
      _CalendarEdit(entry, palette: _palette),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scribble = theme.appearance == AppTheme.sv;
    final kindText =
        scribble ? const TextStyle(fontWeight: FontWeight.w700) : null;
    return _popupAlert(
      context,
      key: const ValueKey('calendar-entry-editor'),
      scrollable: true,
      title: AppText(
        widget.entry == null ? 'add task or event' : 'edit calendar entry',
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              for (final kind in CalendarEntryKind.values)
                Expanded(
                  child: Semantics(
                    selected: kind == _kind,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: OutlinedButton(
                        key: ValueKey('calendar-kind-${kind.name}'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: kind == _kind
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: .18)
                              : null,
                        ),
                        onPressed: () => setState(() => _kind = kind),
                        child: AppText(kind.name, style: kindText),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('calendar-entry-title'),
              controller: _title,
              decoration: InputDecoration(
                labelText: localizeText(context, 'title'),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            for (final start in [true, false])
              ListTile(
                dense: !scribble,
                key: ValueKey(
                    start ? 'calendar-start-date' : 'calendar-end-date'),
                contentPadding: EdgeInsets.zero,
                leading: _calendarIcon(
                    Theme.of(context), Icons.calendar_month_outlined,
                    size: 24),
                title: AppText(start ? 'start date' : 'end date'),
                subtitle: Text(labels.formatFullDate(start ? _start : _end)),
                onTap: () => _pickDate(start: start),
              ),
            if (_start != _end)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _end = _start),
                  child: AppText('same day'),
                ),
              ),
            _IconPressScope(
              child: ListTile(
                dense: !scribble,
                key: const ValueKey('calendar-entry-colour'),
                contentPadding: EdgeInsets.zero,
                leading: const _CalendarPaletteIcon(),
                title: AppText('colour'),
                trailing: _CalendarSwatchFace(
                  size: 26,
                  colour: _colour == null
                      ? _defaultCalendarEntryColour(Theme.of(context), _kind)
                      : Color(_colour!),
                ),
                onTap: _chooseColour,
              ),
            ),
            if (_kind == CalendarEntryKind.task && widget.entry != null)
              ListTile(
                dense: !scribble,
                key: const ValueKey('calendar-complete-task'),
                contentPadding: EdgeInsets.zero,
                leading: _AppIcon(_completed
                    ? Icons.check_box_outlined
                    : Icons.check_box_outline_blank),
                title: AppText('completed'),
                selected: _completed,
                onTap: () => setState(() => _completed = !_completed),
              ),
            ListTile(
              key: const ValueKey('calendar-entry-time'),
              dense: !scribble,
              contentPadding: EdgeInsets.zero,
              leading: _calendarIcon(theme, Icons.access_time),
              title: const AppText('set time'),
              subtitle: _time == null ? null : Text(_time!.format(context)),
              trailing: _time == null
                  ? null
                  : IconButton(
                      tooltip: localizeText(context, 'clear time'),
                      icon: const _AppIcon(Icons.close_rounded),
                      onPressed: () => setState(() {
                        _time = null;
                        _alarm = false;
                        _showAlarmError = false;
                      }),
                    ),
              onTap: _pickTime,
            ),
            SwitchListTile(
              key: const ValueKey('calendar-entry-alarm'),
              dense: !scribble,
              contentPadding: EdgeInsets.zero,
              title: const AppText('alarm'),
              subtitle: _showAlarmError
                  ? AppText('Choose an alarm time in the future.',
                      style: TextStyle(color: theme.colorScheme.error))
                  : null,
              value: _alarm,
              onChanged: (enabled) {
                if (enabled && _time == null) {
                  _pickTime(enableAlarm: true);
                } else {
                  setState(() {
                    _alarm = enabled;
                    _showAlarmError = false;
                  });
                }
              },
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('calendar-entry-note'),
              controller: _note,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  InputDecoration(labelText: localizeText(context, 'note')),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.entry != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _CalendarEdit(null)),
            child: AppText('delete'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: AppText('cancel'),
        ),
        _BrightActionButton(
          key: const ValueKey('calendar-save-entry'),
          onPressed: _title.text.trim().isEmpty ? null : _save,
          child: AppText('save'),
        ),
      ],
    );
  }
}
