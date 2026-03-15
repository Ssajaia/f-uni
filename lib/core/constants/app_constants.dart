/// Central constants for the F Uni application.
library;

class AppConstants {
  AppConstants._();

  static const String appName = 'F Uni';
  static const String scheduleFileName = 'schedule.json';
  static const String backupPrefix = 'f_uni_backup_';

  /// Days of the week displayed in timetable columns.
  static const List<String> weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Lecture time slots: 50-min lecture + 10-min break, 09:00–21:00.
  static const List<String> timeSlots = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
    '21:00',
  ];

  /// End times corresponding to each start slot (50-minute lectures).
  static const List<String> slotEndTimes = [
    '09:50',
    '10:50',
    '11:50',
    '12:50',
    '13:50',
    '14:50',
    '15:50',
    '16:50',
    '17:50',
    '18:50',
    '19:50',
    '20:50',
    '21:00',
  ];

  /// Pixel height of each time-slot row in the timetable grid.
  static const double slotHeight = 100.0;

  /// Pixel width of each day column in the timetable grid.
  static const double dayColumnWidth = 150.0;

  /// Width of the left-hand time label column.
  static const double timeLabelWidth = 80.0;

  /// Preset colours shown in the colour picker.
  static const List<String> presetColors = [
    '#4285F4',
    '#DB4437',
    '#0F9D58',
    '#F4B400',
    '#9C27B0',
    '#00BCD4',
    '#FF5722',
    '#795548',
    '#607D8B',
    '#E91E63',
  ];
}
