enum CalendarEntryKind { task, event }

/// An all-day entry with inclusive, local calendar dates.
class CalendarEntry {
  const CalendarEntry({
    required this.id,
    required this.title,
    required this.kind,
    required this.start,
    required this.end,
    this.completed = false,
    this.colour,
  });

  final String id;
  final String title;
  final CalendarEntryKind kind;
  final DateTime start;
  final DateTime end;
  final bool completed;
  final int? colour;

  bool overlaps(DateTime first, DateTime last) =>
      !start.isAfter(last) && !end.isBefore(first);

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'kind': kind.name,
        'start': calendarDateText(start),
        'end': calendarDateText(end),
        if (completed) 'completed': true,
        if (colour != null) 'colour': colour,
      };

  factory CalendarEntry.fromJson(Map<String, dynamic> json) {
    final start = parseCalendarDate(json['start']);
    final end = parseCalendarDate(json['end']);
    final id = json['id'];
    final title = json['title'];
    final completed = json['completed'];
    final colour = json['colour'];
    final kind = switch (json['kind']) {
      'task' => CalendarEntryKind.task,
      'event' => CalendarEntryKind.event,
      _ => null,
    };
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        kind == null ||
        start == null ||
        end == null ||
        end.isBefore(start) ||
        (colour != null && !isCalendarColour(colour)) ||
        (completed != null && completed is! bool) ||
        (completed == true && kind != CalendarEntryKind.task)) {
      throw const FormatException('Invalid calendar entry.');
    }
    return CalendarEntry(
      id: id,
      title: title,
      kind: kind,
      start: start,
      end: end,
      completed: completed == true,
      colour: colour as int?,
    );
  }
}

bool isCalendarColour(Object? value) =>
    value is int && value >= 0xFF000000 && value <= 0xFFFFFFFF;

String calendarDateText(DateTime date) =>
    date.toIso8601String().split('T').first;

DateTime? parseCalendarDate(Object? value) {
  if (value is! String || value.length != 10) return null;
  final date = DateTime.tryParse(value);
  return date != null && date.year > 0 && calendarDateText(date) == value
      ? date
      : null;
}
