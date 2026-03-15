import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../data/models/lecture.dart';
import '../../../data/models/schedule.dart';
import '../../../data/repositories/schedule_repository.dart';
import '../../../core/utils/time_utils.dart';

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

/// Singleton repository provider.
final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepository(),
);

/// Main schedule state notifier.
final scheduleControllerProvider =
    AsyncNotifierProvider<ScheduleController, Schedule>(
  ScheduleController.new,
);

/// Derived provider: IDs of lectures that have at least one time conflict.
final conflictIdsProvider = Provider<Set<String>>((ref) {
  return ref.watch(scheduleControllerProvider).when(
        data: (s) => _detectConflicts(s.lectures),
        loading: () => {},
        error: (_, __) => {},
      );
});

/// Filter state.
final dayFilterProvider = StateProvider<String?>((ref) => null);
final subjectFilterProvider = StateProvider<String?>((ref) => null);

/// Filtered lectures respecting day and subject filters.
final filteredLecturesProvider = Provider<List<Lecture>>((ref) {
  final dayFilter = ref.watch(dayFilterProvider);
  final subjectFilter = ref.watch(subjectFilterProvider);

  return ref.watch(scheduleControllerProvider).when(
        data: (s) {
          var list = s.lectures;
          if (dayFilter != null) {
            list = list.where((l) => l.day == dayFilter).toList();
          }
          if (subjectFilter != null && subjectFilter.isNotEmpty) {
            final query = subjectFilter.toLowerCase();
            list = list
                .where((l) => l.subject.toLowerCase().contains(query))
                .toList();
          }
          return list;
        },
        loading: () => [],
        error: (_, __) => [],
      );
});

// ---------------------------------------------------------------------------
// Conflict detection
// ---------------------------------------------------------------------------

Set<String> _detectConflicts(List<Lecture> lectures) {
  final conflicting = <String>{};
  for (int i = 0; i < lectures.length; i++) {
    for (int j = i + 1; j < lectures.length; j++) {
      final a = lectures[i];
      final b = lectures[j];
      if (a.day == b.day &&
          TimeUtils.overlaps(a.startTime, a.endTime, b.startTime, b.endTime)) {
        conflicting
          ..add(a.id)
          ..add(b.id);
      }
    }
  }
  return conflicting;
}

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

/// Manages async schedule state and delegates persistence to [ScheduleRepository].
class ScheduleController extends AsyncNotifier<Schedule> {
  late ScheduleRepository _repo;

  @override
  Future<Schedule> build() async {
    _repo = ref.read(scheduleRepositoryProvider);
    return _repo.load();
  }

  Future<void> addLecture(Lecture lecture) async {
    final current = state.value ?? Schedule.empty();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.addLecture(current, lecture));
  }

  Future<void> updateLecture(Lecture lecture) async {
    final current = state.value ?? Schedule.empty();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.updateLecture(current, lecture));
  }

  Future<void> deleteLecture(String id) async {
    final current = state.value ?? Schedule.empty();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.deleteLecture(current, id));
  }

  Future<void> importFromFile(File file) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.importFromFile(file));
  }

  Future<String> backup() => _repo.backup();

  Future<void> importFromString(String jsonString) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.importFromString(jsonString));
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.load);
  }
}
