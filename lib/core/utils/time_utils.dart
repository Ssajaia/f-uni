/// Utility functions for time parsing and slot calculations.
library;

class TimeUtils {
  TimeUtils._();

  /// Parses "HH:MM" into total minutes since midnight.
  static int toMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// Returns true if [aStart]..[aEnd] overlaps [bStart]..[bEnd].
  /// Two lectures overlap when one starts before the other ends.
  static bool overlaps(
    String aStart,
    String aEnd,
    String bStart,
    String bEnd,
  ) {
    final aS = toMinutes(aStart);
    final aE = toMinutes(aEnd);
    final bS = toMinutes(bStart);
    final bE = toMinutes(bEnd);
    return aS < bE && bS < aE;
  }

  /// Returns the row index (0-based) for [startTime] in the 09:00–21:00 grid.
  /// Returns -1 if the time is outside the grid.
  static int slotIndex(String startTime) {
    const base = 9 * 60; // 09:00
    const end = 21 * 60; // 21:00
    final minutes = toMinutes(startTime);
    if (minutes < base || minutes >= end) return -1;
    return (minutes - base) ~/ 60;
  }

  /// How many 60-min rows a lecture spans (minimum 1).
  static int slotSpan(String startTime, String endTime) {
    final diff = toMinutes(endTime) - toMinutes(startTime);
    return (diff / 60).ceil().clamp(1, 12);
  }
}
