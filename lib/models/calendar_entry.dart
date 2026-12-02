enum CalendarEntryKind { task, event }

/// A calendar entry with inclusive local dates and an optional start time.
class CalendarEntry {
  const CalendarEntry({
    required this.id,
    required this.title,
    required this.kind,
    required this.start,
    required this.end,
    this.completed = false,
    this.colour,
    this.minuteOfDay,
    this.alarmEnabled = false,
    this.note = '',
  });

  final String id;
  final String title;
  final CalendarEntryKind kind;
  final DateTime start;
  final DateTime end;
  final bool completed;
  final int? colour;
  final int? minuteOfDay;
  final bool alarmEnabled;
  final String note;

  DateTime? get alarmAt {
    final minutes = minuteOfDay;
    if (!alarmEnabled || completed || minutes == null) return null;
    return DateTime(
        start.year, start.month, start.day, minutes ~/ 60, minutes % 60);
  }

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
        if (minuteOfDay != null) 'minuteOfDay': minuteOfDay,
        if (alarmEnabled) 'alarmEnabled': true,
        if (note.isNotEmpty) 'note': note,
      };

  factory CalendarEntry.fromJson(Map<String, dynamic> json) {
    final start = parseCalendarDate(json['start']);
    final end = parseCalendarDate(json['end']);
    final id = json['id'];
    final title = json['title'];
    final completed = json['completed'];
    final colour = json['colour'];
    final minutes = json['minuteOfDay'];
    final alarm = json['alarmEnabled'];
    final note = json['note'];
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
        (completed == true && kind != CalendarEntryKind.task) ||
        (minutes != null &&
            (minutes is! int || minutes < 0 || minutes >= 1440)) ||
        (alarm != null && alarm is! bool) ||
        (alarm == true && minutes == null) ||
        (note != null && note is! String)) {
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
      minuteOfDay: minutes as int?,
      alarmEnabled: alarm == true,
      note: note as String? ?? '',
    );
  }
}

bool isCalendarColour(Object? value) =>
    value is int && value >= 0xFF000000 && value <= 0xFFFFFFFF;

String calendarDateText(DateTime date) =>
    date.toIso8601String().split('T').first;

DateTime calendarWeekStart(DateTime date) =>
    DateTime(date.year, date.month, date.day - date.weekday + DateTime.monday);

int calendarWeekNumber(DateTime date) {
  // The Thursday sets the ISO week-year. Use UTC calendar dates to avoid DST
  // making a day shorter or longer than 24 hours.
  final thursday = DateTime.utc(
      date.year, date.month, date.day + DateTime.thursday - date.weekday);
  return thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7 + 1;
}

DateTime? parseCalendarDate(Object? value) {
  if (value is! String || value.length != 10) return null;
  final date = DateTime.tryParse(value);
  return date != null && date.year > 0 && calendarDateText(date) == value
      ? date
      : null;
}
