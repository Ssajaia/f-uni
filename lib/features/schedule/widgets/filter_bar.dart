import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../controllers/schedule_controller.dart';

/// Horizontal filter bar shown above the timetable.
/// Lets the user filter by day and search by subject keyword.
class FilterBar extends ConsumerStatefulWidget {
  const FilterBar({super.key});

  @override
  ConsumerState<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<FilterBar> {
  final _searchCtl = TextEditingController();

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dayFilter = ref.watch(dayFilterProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subject search
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _searchCtl,
            decoration: InputDecoration(
              hintText: 'Filter by subject…',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchCtl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtl.clear();
                        ref.read(subjectFilterProvider.notifier).state = null;
                      },
                    )
                  : null,
              isDense: true,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            onChanged: (v) =>
                ref.read(subjectFilterProvider.notifier).state =
                    v.isEmpty ? null : v,
          ),
        ),

        // Day chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              // "All" chip
              _DayChip(
                label: 'All',
                selected: dayFilter == null,
                onTap: () =>
                    ref.read(dayFilterProvider.notifier).state = null,
              ),
              ...AppConstants.weekDays.map(
                (d) => _DayChip(
                  label: d.substring(0, 3),
                  selected: dayFilter == d,
                  onTap: () =>
                      ref.read(dayFilterProvider.notifier).state =
                          dayFilter == d ? null : d,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (_) => onTap(),
        visualDensity: VisualDensity.compact,
        selectedColor: theme.colorScheme.primary,
        checkmarkColor: theme.colorScheme.onPrimary,
        labelStyle: TextStyle(
          color: selected ? theme.colorScheme.onPrimary : null,
          fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
    );
  }
}
