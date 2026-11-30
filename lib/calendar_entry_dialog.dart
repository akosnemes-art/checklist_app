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
  late CalendarEntryKind _kind = widget.entry?.kind ?? CalendarEntryKind.event;
  late DateTime _start = widget.entry?.start ?? widget.day;
  late DateTime _end = widget.entry?.end ?? widget.day;
  late bool _completed = widget.entry?.completed ?? false;
  late int? _colour = widget.entry?.colour;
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
      if (start) {
        final sameDay = _start == _end;
        _start = selected;
        if (sameDay || _end.isBefore(selected)) _end = selected;
      } else {
        _end = selected;
      }
    });
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    Navigator.pop(
      context,
      _CalendarEdit(
          CalendarEntry(
            id: widget.entry?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            kind: _kind,
            start: _start,
            end: _end,
            completed: _kind == CalendarEntryKind.task && _completed,
            colour: _colour,
          ),
          palette: _palette),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scribble = theme.appearance == AppTheme.sv;
    final editorText = scribble ? const TextStyle(fontSize: 24) : null;
    final kindText = editorText?.copyWith(fontWeight: FontWeight.w700);
    return _popupAlert(
      context,
      key: const ValueKey('calendar-entry-editor'),
      scrollable: true,
      title: AppText(
        widget.entry == null ? 'add task or event' : 'edit calendar entry',
        style: scribble ? const TextStyle(fontSize: 32) : null,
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
              style: editorText,
              decoration: InputDecoration(
                labelText: localizeText(context, 'title'),
                labelStyle: editorText,
                floatingLabelStyle: editorText,
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            for (final start in [true, false])
              ListTile(
                dense: true,
                key: ValueKey(
                    start ? 'calendar-start-date' : 'calendar-end-date'),
                contentPadding: EdgeInsets.zero,
                leading: _calendarIcon(
                    Theme.of(context), Icons.calendar_month_outlined,
                    size: 24),
                title: AppText(start ? 'start date' : 'end date',
                    style: editorText),
                subtitle: Text(labels.formatFullDate(start ? _start : _end),
                    style: editorText),
                onTap: () => _pickDate(start: start),
              ),
            if (_start != _end)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _end = _start),
                  child: AppText('same day', style: editorText),
                ),
              ),
            _IconPressScope(
              child: ListTile(
                dense: true,
                key: const ValueKey('calendar-entry-colour'),
                contentPadding: EdgeInsets.zero,
                leading: const _CalendarPaletteIcon(),
                title: AppText('colour', style: editorText),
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
                dense: true,
                key: const ValueKey('calendar-complete-task'),
                contentPadding: EdgeInsets.zero,
                leading: _AppIcon(_completed
                    ? Icons.check_box_outlined
                    : Icons.check_box_outline_blank),
                title: AppText('completed', style: editorText),
                selected: _completed,
                onTap: () => setState(() => _completed = !_completed),
              ),
          ],
        ),
      ),
      actions: [
        if (widget.entry != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _CalendarEdit(null)),
            child: AppText('delete', style: editorText),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: AppText('cancel', style: editorText),
        ),
        _BrightActionButton(
          key: const ValueKey('calendar-save-entry'),
          onPressed: _title.text.trim().isEmpty ? null : _save,
          child: AppText('save', style: editorText),
        ),
      ],
    );
  }
}
