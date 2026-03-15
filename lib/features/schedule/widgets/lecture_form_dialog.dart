import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/color_utils.dart';
import '../../../data/models/lecture.dart';

/// Modal bottom-sheet form for adding or editing a [Lecture].
///
/// Returns the filled-in [Lecture] on save, or null on cancel.
class LectureFormDialog extends StatefulWidget {
  const LectureFormDialog({super.key, this.existing});

  /// When non-null the form is pre-populated for editing.
  final Lecture? existing;

  static Future<Lecture?> show(BuildContext context, {Lecture? existing}) {
    return showModalBottomSheet<Lecture>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LectureFormDialog(existing: existing),
    );
  }

  @override
  State<LectureFormDialog> createState() => _LectureFormDialogState();
}

class _LectureFormDialogState extends State<LectureFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _subject;
  late TextEditingController _lecturer;
  late TextEditingController _room;
  late TextEditingController _building;
  late TextEditingController _notes;

  late String _day;
  late String _startTime;
  late String _endTime;
  late Color _color;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _subject = TextEditingController(text: e?.subject ?? '');
    _lecturer = TextEditingController(text: e?.lecturer ?? '');
    _room = TextEditingController(text: e?.room ?? '');
    _building = TextEditingController(text: e?.building ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _day = e?.day ?? AppConstants.weekDays.first;
    _startTime = e?.startTime ?? AppConstants.timeSlots.first;
    _endTime = e?.endTime ?? AppConstants.slotEndTimes.first;
    _color = e != null
        ? ColorUtils.fromHex(e.color)
        : ColorUtils.fromHex(AppConstants.presetColors.first);
  }

  @override
  void dispose() {
    _subject.dispose();
    _lecturer.dispose();
    _room.dispose();
    _building.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _pickColor() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pick colour'),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: _color,
            availableColors:
                AppConstants.presetColors.map(ColorUtils.fromHex).toList(),
            onColorChanged: (c) => setState(() => _color = c),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final lecture = Lecture(
      id: widget.existing?.id ?? '',
      subject: _subject.text.trim(),
      lecturer: _lecturer.text.trim(),
      room: _room.text.trim(),
      building: _building.text.trim(),
      day: _day,
      startTime: _startTime,
      endTime: _endTime,
      notes: _notes.text.trim(),
      color: ColorUtils.toHex(_color),
    );
    Navigator.pop(context, lecture);
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollCtl) => Form(
          key: _formKey,
          child: ListView(
            controller: scrollCtl,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'Edit Lecture' : 'Add Lecture',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),

              _field(_subject, 'Subject *', required: true),
              _field(_lecturer, 'Lecturer *', required: true),
              Row(children: [
                Expanded(child: _field(_room, 'Room *', required: true)),
                const SizedBox(width: 12),
                Expanded(child: _field(_building, 'Building *', required: true)),
              ]),

              // Day picker
              _label('Day'),
              DropdownButtonFormField<String>(
                value: _day,
                decoration: _inputDec(),
                items: AppConstants.weekDays
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _day = v!),
              ),
              const SizedBox(height: 12),

              // Time pickers
              Row(children: [
                Expanded(child: _timeDropdown('Start', _startTime, AppConstants.timeSlots, (v) => setState(() => _startTime = v!))),
                const SizedBox(width: 12),
                Expanded(child: _timeDropdown('End', _endTime, AppConstants.slotEndTimes, (v) => setState(() => _endTime = v!))),
              ]),

              _field(_notes, 'Notes', maxLines: 2),

              // Colour
              _label('Colour'),
              GestureDetector(
                onTap: _pickColor,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: theme.colorScheme.outline.withValues(alpha: 0.4)),
                  ),
                  child: Center(
                    child: Text(
                      ColorUtils.toHex(_color),
                      style: TextStyle(
                        color: ColorUtils.onColor(_color),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Action buttons
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Save' : 'Add'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctl,
    String label, {
    bool required = false,
    int maxLines = 1,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: ctl,
          maxLines: maxLines,
          decoration: _inputDec(label: label),
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
              : null,
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
      );

  InputDecoration _inputDec({String? label}) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );

  Widget _timeDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        DropdownButtonFormField<String>(
          value: value,
          decoration: _inputDec(),
          isExpanded: true,
          items: options
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
      ]);
}
