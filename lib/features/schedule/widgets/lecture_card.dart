import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/color_utils.dart';
import '../../../data/models/lecture.dart';

/// A compact card that represents a single [Lecture] in the timetable grid.
///
/// Tap → detail view. Long-press → edit/delete context menu.
/// When [isConflicting] is true the card turns red and shows a warning icon.
class LectureCard extends StatelessWidget {
  const LectureCard({
    super.key,
    required this.lecture,
    required this.isConflicting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.height,
  });

  final Lecture lecture;
  final bool isConflicting;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final bg = isConflicting ? AppTheme.conflictColor : lecture.flutterColor;
    final fg = ColorUtils.onColor(bg);

    return Semantics(
      label: '${lecture.subject} with ${lecture.lecturer}, '
          '${lecture.startTime}–${lecture.endTime}, room ${lecture.room}'
          '${isConflicting ? ", conflict detected" : ""}',
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: height,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            onLongPress: () => _showMenu(context),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 24, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lecture.subject,
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lecture.lecturer,
                        style: TextStyle(
                          color: fg.withValues(alpha: 0.85),
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${lecture.room} · ${lecture.building}',
                        style: TextStyle(
                          color: fg.withValues(alpha: 0.75),
                          fontSize: 9,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${lecture.startTime}–${lecture.endTime}',
                        style: TextStyle(
                          color: fg.withValues(alpha: 0.8),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isConflicting)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 14,
                      color: fg.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final rb = context.findRenderObject() as RenderBox;
    final offset = rb.localToGlobal(Offset.zero, ancestor: overlay);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy,
        overlay.size.width - offset.dx - rb.size.width,
        overlay.size.height - offset.dy,
      ),
      items: const [
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: Icon(Icons.edit),
            title: Text('Edit'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Delete'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    ).then((v) {
      if (v == 'edit') onEdit();
      if (v == 'delete') onDelete();
    });
  }
}
