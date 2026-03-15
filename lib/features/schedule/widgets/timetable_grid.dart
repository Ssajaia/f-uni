import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/time_utils.dart';
import '../../../data/models/lecture.dart';
import '../controllers/schedule_controller.dart';
import 'lecture_card.dart';
import 'lecture_form_dialog.dart';

/// Full-screen scrollable timetable grid.
///
/// Layout:
///   - Left column : time labels 09:00–21:00
///   - Day columns : one per day Mon–Sun, lectures placed as Positioned blocks
///
/// Doubly scrollable: outer = vertical, inner = horizontal.
class TimetableGrid extends ConsumerWidget {
  const TimetableGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredLectures = ref.watch(filteredLecturesProvider);
    final conflictIds = ref.watch(conflictIdsProvider);
    final theme = Theme.of(context);

    // Group by day once so each column does no extra work.
    final byDay = <String, List<Lecture>>{
      for (final day in AppConstants.weekDays)
        day: filteredLectures.where((l) => l.day == day).toList(),
    };

    final slotCount = AppConstants.timeSlots.length;
    final gridHeight = slotCount * AppConstants.slotHeight;
    final totalWidth = AppConstants.timeLabelWidth +
        AppConstants.weekDays.length * AppConstants.dayColumnWidth;

    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: totalWidth,
          child: Column(
            children: [
              // ── Day header row ───────────────────────────────────────────
              Row(
                children: [
                  _TimeLabel('', header: true, theme: theme),
                  ...AppConstants.weekDays
                      .map((d) => _DayHeader(day: d, theme: theme)),
                ],
              ),
              const Divider(height: 1),

              // ── Grid body ────────────────────────────────────────────────
              SizedBox(
                height: gridHeight,
                child: Stack(
                  children: [
                    // Horizontal grid lines
                    _GridLines(slotCount: slotCount),

                    // Time label column
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: AppConstants.timeLabelWidth,
                      child: Column(
                        children: AppConstants.timeSlots
                            .map((t) => _TimeLabel(t, theme: theme))
                            .toList(),
                      ),
                    ),

                    // Day columns
                    Positioned(
                      left: AppConstants.timeLabelWidth,
                      top: 0,
                      bottom: 0,
                      right: 0,
                      child: Row(
                        children: AppConstants.weekDays.map((day) {
                          return _DayColumn(
                            day: day,
                            lectures: byDay[day]!,
                            conflictIds: conflictIds,
                            onEdit: (lecture) async {
                              final updated = await LectureFormDialog.show(
                                  context,
                                  existing: lecture);
                              if (updated == null) return;
                              await ref
                                  .read(scheduleControllerProvider.notifier)
                                  .updateLecture(updated);
                            },
                            onDelete: (lecture) async {
                              final confirmed = await _confirmDelete(
                                  context, lecture);
                              if (confirmed) {
                                await ref
                                    .read(scheduleControllerProvider.notifier)
                                    .deleteLecture(lecture.id);
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, Lecture lecture) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete lecture?'),
        content: Text('Remove "${lecture.subject}" from the schedule?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    return result ?? false;
  }
}

// ---------------------------------------------------------------------------
// Time label cell
// ---------------------------------------------------------------------------

class _TimeLabel extends StatelessWidget {
  const _TimeLabel(this.text, {required this.theme, this.header = false});

  final String text;
  final ThemeData theme;
  final bool header;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppConstants.timeLabelWidth,
      height: header ? 36 : AppConstants.slotHeight,
      child: Center(
        child: Text(
          text,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: header ? FontWeight.w700 : FontWeight.normal,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Day header cell
// ---------------------------------------------------------------------------

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.theme});

  final String day;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppConstants.dayColumnWidth,
      height: 36,
      child: Center(
        child: Text(
          day.substring(0, 3).toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Grid line painter
// ---------------------------------------------------------------------------

class _GridLines extends StatelessWidget {
  const _GridLines({required this.slotCount});

  final int slotCount;

  @override
  Widget build(BuildContext context) {
    final color =
        Theme.of(context).dividerColor.withValues(alpha: 0.3);
    return SizedBox.expand(
      child: CustomPaint(
        painter: _GridPainter(slotCount: slotCount, color: color),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.slotCount, required this.color});

  final int slotCount;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;
    for (int i = 0; i <= slotCount; i++) {
      final y = i * AppConstants.slotHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Single day column
// ---------------------------------------------------------------------------

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    super.key,
    required this.day,
    required this.lectures,
    required this.conflictIds,
    required this.onEdit,
    required this.onDelete,
  });

  final String day;
  final List<Lecture> lectures;
  final Set<String> conflictIds;
  final Future<void> Function(Lecture) onEdit;
  final Future<void> Function(Lecture) onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppConstants.dayColumnWidth,
      child: Stack(
        children: lectures.map((lecture) {
          final rowIdx = TimeUtils.slotIndex(lecture.startTime);
          if (rowIdx < 0) return const SizedBox.shrink();

          final top = rowIdx * AppConstants.slotHeight;
          final span =
              TimeUtils.slotSpan(lecture.startTime, lecture.endTime);
          final height = span * AppConstants.slotHeight - 4;

          return Positioned(
            top: top,
            left: 2,
            right: 2,
            height: height,
            child: LectureCard(
              lecture: lecture,
              isConflicting: conflictIds.contains(lecture.id),
              onTap: () => _showDetail(context, lecture),
              onEdit: () => onEdit(lecture),
              onDelete: () => onDelete(lecture),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showDetail(BuildContext context, Lecture lecture) {
    showDialog<void>(
      context: context,
      builder: (_) => _LectureDetailDialog(
        lecture: lecture,
        isConflicting: conflictIds.contains(lecture.id),
        onEdit: () {
          Navigator.pop(context);
          onEdit(lecture);
        },
        onDelete: () {
          Navigator.pop(context);
          onDelete(lecture);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lecture detail dialog
// ---------------------------------------------------------------------------

class _LectureDetailDialog extends StatelessWidget {
  const _LectureDetailDialog({
    required this.lecture,
    required this.isConflicting,
    required this.onEdit,
    required this.onDelete,
  });

  final Lecture lecture;
  final bool isConflicting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: lecture.flutterColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            lecture.subject,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ]),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isConflicting)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(children: [
                Icon(Icons.warning_amber_rounded,
                    color: Color(0xFFD32F2F), size: 16),
                SizedBox(width: 6),
                Text(
                  'Conflict detected',
                  style: TextStyle(
                    color: Color(0xFFD32F2F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]),
            ),
          _row(Icons.person, lecture.lecturer),
          _row(Icons.room, '${lecture.room} · ${lecture.building}'),
          _row(Icons.schedule,
              '${lecture.day}  ${lecture.startTime}–${lecture.endTime}'),
          if (lecture.notes.isNotEmpty) _row(Icons.notes, lecture.notes),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete'),
        ),
        FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit),
          label: const Text('Edit'),
        ),
      ],
    );
  }

  Widget _row(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
          ],
        ),
      );
}
