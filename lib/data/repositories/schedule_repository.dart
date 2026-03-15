import 'dart:convert';
import 'dart:io';

import 'package:uuid/uuid.dart';

import '../models/lecture.dart';
import '../models/schedule.dart';
import '../services/file_service.dart';

/// Repository that exposes CRUD operations on [Schedule].
///
/// All mutations are immediately persisted to schedule.json via [FileService].
class ScheduleRepository {
  ScheduleRepository({FileService? fileService})
      : _fs = fileService ?? FileService();

  final FileService _fs;
  final _uuid = const Uuid();

  // ---------------------------------------------------------------------------
  // Read
  // ---------------------------------------------------------------------------

  /// Loads and returns the current [Schedule] from disk.
  Future<Schedule> load() async {
    try {
      final raw = await _fs.readSchedule();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Schedule.fromJson(json);
    } catch (_) {
      // If parsing fails, start fresh rather than crashing.
      return Schedule.empty();
    }
  }

  // ---------------------------------------------------------------------------
  // Write helpers
  // ---------------------------------------------------------------------------

  Future<void> _persist(Schedule schedule) =>
      _fs.writeSchedule(schedule.toJson());

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  /// Adds [lecture] with a freshly generated UUID and persists.
  Future<Schedule> addLecture(Schedule current, Lecture lecture) async {
    final withId = lecture.copyWith(id: _uuid.v4());
    final updated = current.copyWith(
      lectures: [...current.lectures, withId],
    );
    await _persist(updated);
    return updated;
  }

  /// Replaces the lecture with [updated.id] and persists.
  Future<Schedule> updateLecture(Schedule current, Lecture updated) async {
    final lectures =
        current.lectures.map((l) => l.id == updated.id ? updated : l).toList();
    final next = current.copyWith(lectures: lectures);
    await _persist(next);
    return next;
  }

  /// Removes the lecture with [id] and persists.
  Future<Schedule> deleteLecture(Schedule current, String id) async {
    final lectures = current.lectures.where((l) => l.id != id).toList();
    final next = current.copyWith(lectures: lectures);
    await _persist(next);
    return next;
  }

  // ---------------------------------------------------------------------------
  // Import / Backup
  // ---------------------------------------------------------------------------

  /// Replaces the current schedule with the content of [importFile].
  /// Validates that the file contains parseable JSON with a "schedule" key.
  Future<Schedule> importFromFile(File importFile) async {
    final raw = await importFile.readAsString();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final schedule = Schedule.fromJson(json);
    await _persist(schedule);
    return schedule;
  }

  /// Writes a timestamped backup to the documents directory.
  Future<String> backup() async {
    final docsPath = await _fs.documentsPath;
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final dest = '$docsPath/f_uni_backup_$timestamp.json';
    await _fs.backup(dest);
    return dest;
  }

  /// Imports a schedule from a raw JSON string instead of a file.
  Future<Schedule> importFromString(String jsonString) async {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final schedule = Schedule.fromJson(json);
    await _persist(schedule);
    return schedule;
  }
}
