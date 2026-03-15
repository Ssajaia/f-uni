import 'lecture.dart';

/// Top-level data model that wraps the list of [Lecture]s.
/// Mirrors the JSON structure: `{ "schedule": [...] }`.
class Schedule {
  const Schedule({required this.lectures});

  final List<Lecture> lectures;

  factory Schedule.fromJson(Map<String, dynamic> json) {
    final list = (json['schedule'] as List<dynamic>? ?? [])
        .map((e) => Lecture.fromJson(e as Map<String, dynamic>))
        .toList();
    return Schedule(lectures: list);
  }

  Map<String, dynamic> toJson() => {
        'schedule': lectures.map((l) => l.toJson()).toList(),
      };

  /// Returns an empty schedule.
  factory Schedule.empty() => const Schedule(lectures: []);

  Schedule copyWith({List<Lecture>? lectures}) =>
      Schedule(lectures: lectures ?? this.lectures);
}
