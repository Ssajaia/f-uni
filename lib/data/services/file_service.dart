import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Low-level service for reading and writing schedule.json.
///
/// Read priority:
///   1. /sdcard/Download/schedule.json  ← drop a file here to import it
///   2. <app-documents>/schedule.json   ← internal persistent copy
///
/// On first launch the internal file is seeded from the bundled asset.
/// The asset is also re-applied whenever the internal file is empty or
/// contains only the old placeholder data (no Georgian characters).
class FileService {
  static const String _fileName = 'schedule.json';
  static const String _downloadsPath = '/sdcard/Download/$_fileName';

  Future<Directory> get _dir => getApplicationDocumentsDirectory();

  /// Internal schedule.json. Seeds from asset when missing OR when the
  /// existing file still contains only the old placeholder English data.
  Future<File> get scheduleFile async {
    final dir = await _dir;
    final file = File('${dir.path}/$_fileName');

    bool needsSeed = !file.existsSync();
    if (!needsSeed) {
      final content = await file.readAsString();
      // Re-seed if the file is empty or contains only the old placeholder
      // (which had "Algorithms", "Dr. Smith" etc. in English).
      if (content.trim().isEmpty || content.contains('"Algorithms"')) {
        needsSeed = true;
      }
    }

    if (needsSeed) {
      final seed = await rootBundle
          .loadString('assets/data/default_schedule.json');
      await file.writeAsString(seed, flush: true);
    }

    return file;
  }

  /// Reads schedule JSON.
  /// Checks /sdcard/Download/schedule.json first; if found, imports it into
  /// internal storage and deletes it from Downloads.
  Future<String> readSchedule() async {
    final dl = File(_downloadsPath);
    if (dl.existsSync()) {
      try {
        final content = await dl.readAsString();
        // Validate it's parseable JSON with a "schedule" key before accepting.
        final decoded = jsonDecode(content) as Map<String, dynamic>;
        if (decoded.containsKey('schedule')) {
          final internal = await _dir;
          final file = File('${internal.path}/$_fileName');
          await file.writeAsString(content, flush: true);
          try { await dl.delete(); } catch (_) {}
          return content;
        }
      } catch (_) {
        // Malformed file in Downloads – ignore and use internal.
      }
    }

    final file = await scheduleFile;
    return file.readAsString();
  }

  /// Atomically writes [json] to internal schedule.json.
  Future<void> writeSchedule(Map<String, dynamic> json) async {
    final file = await scheduleFile;
    final encoded = const JsonEncoder.withIndent('  ').convert(json);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(encoded, flush: true);
    await tmp.rename(file.path);
  }

  Future<void> backup(String destination) async {
    final src = await scheduleFile;
    await src.copy(destination);
  }

  Future<String> get documentsPath async {
    final dir = await _dir;
    return dir.path;
  }
}