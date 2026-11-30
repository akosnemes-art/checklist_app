part of 'main.dart';

typedef _CalendarRangeSegment = ({
  CalendarEntry entry,
  DateTime firstDay,
  int first,
  int last,
  int lane,
});

List<_CalendarRangeSegment> _calendarRangeSegments(
    List<DateTime?> week, List<CalendarEntry> entries) {
  final occupiedThrough = List.filled(4, -1);
  final result = <_CalendarRangeSegment>[];
  for (final entry in entries) {
    bool contains(DateTime? day) => day != null && entry.overlaps(day, day);
    final first = week.indexWhere(contains);
    if (first == -1) continue;
    final lane = occupiedThrough.indexWhere((last) => last < first);
    if (lane == -1) continue;
    final last = week.lastIndexWhere(contains);
    occupiedThrough[lane] = last;
    result.add((
      entry: entry,
      firstDay: week[first]!,
      first: first,
      last: last,
      lane: lane
    ));
  }
  return result;
}

double _calendarLaneHeight(double rowHeight, int lanes) =>
    lanes == 0 ? 0 : ((rowHeight - 27) / lanes).clamp(0, 20);

class _CalendarRangeRow extends StatelessWidget {
  const _CalendarRangeRow({
    required this.segments,
    required this.gap,
    required this.onEdit,
    required this.child,
  });

  final List<_CalendarRangeSegment> segments;
  final double gap;
  final ValueChanged<CalendarEntry> onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count =
        segments.fold(0, (count, segment) => math.max(count, segment.lane + 1));
    return LayoutBuilder(builder: (context, constraints) {
      final pitch = (constraints.maxWidth + gap) / 7;
      final height = _calendarLaneHeight(constraints.maxHeight, count);
      return Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (height > 3)
            for (final segment in segments)
              PositionedDirectional(
                start: segment.first * pitch + 3,
                width: (segment.last - segment.first + 1) * pitch - gap - 6,
                bottom: 12 + (count - segment.lane - 1) * height,
                height: height - 1,
                child: _CalendarRangeBar(
                  key: ValueKey(
                      'calendar-range-${segment.entry.id}-${calendarDateText(segment.firstDay)}'),
                  entry: segment.entry,
                  onTap: () => onEdit(segment.entry),
                ),
              ),
        ],
      );
    });
  }
}

class _CalendarRangeBar extends StatelessWidget {
  const _CalendarRangeBar(
      {required super.key, required this.entry, required this.onTap});

  final CalendarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = _calendarEntryColour(theme, entry);
    final edge =
        BorderSide(color: Color.lerp(colour, theme.colorScheme.outline, .35)!);
    final shape = switch (theme.appearance) {
      AppTheme.cyberpunk => const BeveledRectangleBorder(
          borderRadius: BorderRadius.only(bottomRight: Radius.circular(4)),
        ).copyWith(side: edge),
      _ => _copperFrame(
          theme,
          RoundedRectangleBorder(
              borderRadius: _pastelRadius(theme, scale: .3), side: edge)),
    };
    return Material(
      color: colour,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: LayoutBuilder(builder: (context, constraints) {
            final style = theme.textTheme.labelSmall;
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style?.copyWith(
                  color: _contrastingInk(colour),
                  height: 1,
                  fontSize: math.min(
                      style.fontSize ?? 11, constraints.maxHeight * .85),
                  decoration:
                      entry.completed ? TextDecoration.lineThrough : null,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
