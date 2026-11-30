import 'dart:convert';
import 'dart:typed_data';

import 'calendar_entry.dart';
import 'checklist_project.dart';

class CalendarBackup {
  const CalendarBackup(this.entries, this.projects);

  final List<CalendarEntry> entries;
  final List<ChecklistProject> projects;

  static bool isScheduled(ChecklistProject project) =>
      project.calendarDay != null || project.reminderDay != null;

  Uint8List encode() => Uint8List.fromList(
        utf8.encode(const JsonEncoder.withIndent('  ').convert({
          'format': 'checklist-calendar',
          'schemaVersion': 1,
          'entries': entries.map((entry) => entry.toJson()).toList(),
          'projects': projects
              .where(isScheduled)
              .map((project) => _calendarProject(project.toJson()))
              .toList(),
        })),
      );

  factory CalendarBackup.decode(Uint8List bytes) {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map<String, dynamic> ||
        json['format'] != 'checklist-calendar' ||
        json['schemaVersion'] != 1) {
      throw const FormatException('Invalid calendar file.');
    }
    final entries = decodeCalendarEntries(json['entries']);
    final projects = _decodeItems(
      json['projects'],
      (json) => ChecklistProject.fromJson(_calendarProject(json)),
      (project) => project.id,
    );
    if (!projects.every(isScheduled)) {
      throw const FormatException('Invalid scheduled checklist.');
    }
    return CalendarBackup(entries, projects);
  }

  // A calendar-only file does not carry private images or the Notes workspace.
  static Map<String, dynamic> _calendarProject(Map<String, dynamic> json) => {
        ...json,
        'coverImagePath': null,
        'tasks': [
          for (final task in json['tasks'] as List<dynamic>)
            {...task as Map<String, dynamic>, 'linkedNoteId': null},
        ],
      };
}

List<CalendarEntry> decodeCalendarEntries(Object? data) =>
    _decodeItems(data, CalendarEntry.fromJson, (entry) => entry.id);

List<T> _decodeItems<T>(Object? data, T Function(Map<String, dynamic>) decode,
    String Function(T) idOf) {
  if (data is! List<dynamic>) throw const FormatException('Invalid items.');
  final ids = <String>{};
  return data.map((item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Invalid item.');
    }
    final entry = decode(item);
    final id = idOf(entry);
    if (id.isEmpty || !ids.add(id)) {
      throw const FormatException('Missing or repeated ID.');
    }
    return entry;
  }).toList();
}
