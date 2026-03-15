import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/schedule_controller.dart';
import '../widgets/conflict_banner.dart';
import '../widgets/filter_bar.dart';
import '../widgets/lecture_form_dialog.dart';
import '../widgets/timetable_grid.dart';

/// Root screen of F Uni.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(scheduleControllerProvider);
    final conflictIds = ref.watch(conflictIdsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset('assets/images/logo.png'),
        ),
        title: const Text('F Uni'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload schedule',
            onPressed: () =>
                ref.read(scheduleControllerProvider.notifier).reload(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) => _onMenuAction(context, ref, v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'import',
                child: ListTile(
                  leading: Icon(Icons.upload_file),
                  title: Text('Import JSON'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'backup',
                child: ListTile(
                  leading: Icon(Icons.save_alt),
                  title: Text('Backup JSON'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (conflictIds.isNotEmpty) ConflictBanner(count: conflictIds.length),
          const FilterBar(),
          const Divider(height: 1),
          Expanded(
            child: scheduleAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text('Failed to load schedule:\n$err',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref
                          .read(scheduleControllerProvider.notifier)
                          .reload(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (_) => const TimetableGrid(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addLecture(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Lecture'),
      ),
    );
  }

  Future<void> _addLecture(BuildContext context, WidgetRef ref) async {
    final lecture = await LectureFormDialog.show(context);
    if (lecture == null) return;
    await ref.read(scheduleControllerProvider.notifier).addLecture(lecture);
  }

  Future<void> _onMenuAction(
      BuildContext context, WidgetRef ref, String action) async {
    switch (action) {
      case 'import':
        await _importJson(context, ref);
      case 'backup':
        await _backupJson(context, ref);
    }
  }

  Future<void> _importJson(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        // withData: true reads file bytes directly — works on Android
        // scoped storage where a path may not be accessible.
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final picked = result.files.single;
      String jsonString;

      if (picked.bytes != null) {
        // Strip UTF-8 BOM (EF BB BF) if present, then decode.
        var bytes = picked.bytes!;
        if (bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF) {
          bytes = bytes.sublist(3);
        }
        jsonString = utf8.decode(bytes, allowMalformed: false);
      } else if (picked.path != null) {
        // Path available (older Android or desktop).
        jsonString = await File(picked.path!).readAsString();
      } else {
        throw Exception('Could not read selected file.');
      }

      // Validate before importing.
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      if (!decoded.containsKey('schedule')) {
        throw const FormatException(
            'Invalid schedule file: missing "schedule" key.');
      }

      await ref
          .read(scheduleControllerProvider.notifier)
          .importFromString(jsonString);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule imported successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  Future<void> _backupJson(BuildContext context, WidgetRef ref) async {
    try {
      final path = await ref.read(scheduleControllerProvider.notifier).backup();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup saved to $path')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    }
  }
}
