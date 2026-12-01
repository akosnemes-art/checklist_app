import 'dart:io';

import 'package:flutter/services.dart';

import '../models/checklist_project.dart';
import '../models/calendar_entry.dart';

class ReminderService {
  static const channelName = 'checklist/reminders';
  static const _channel = MethodChannel(channelName);

  Future<void> sync(
      List<ChecklistProject> projects, List<CalendarEntry> entries) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    await _channel.invokeMethod<void>('sync', schedule(projects, entries));
  }

  Future<void> requestExactAlarmAccess() =>
      _channel.invokeMethod<void>('requestExactAlarmAccess');

  static List<Map<String, Object>> schedule(
    List<ChecklistProject> projects,
    List<CalendarEntry> entries,
  ) =>
      [
        for (final project in projects)
          if (project.reminderAt case final time?)
            {
              'id': 'checklist:${project.id}',
              'title': project.name,
              'timeMillis': time.millisecondsSinceEpoch
            },
        for (final entry in entries)
          if (entry.alarmAt case final time?)
            {
              'id': 'calendar:${entry.id}',
              'title': entry.title,
              'timeMillis': time.millisecondsSinceEpoch,
            },
      ];
}
