import 'package:flutter/material.dart';
import '../../core/utils/color_utils.dart';

/// Represents a single university lecture entry.
@immutable
class Lecture {
  const Lecture({
    required this.id,
    required this.subject,
    required this.lecturer,
    required this.room,
    required this.building,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.notes,
    required this.color,
  });

  final String id;
  final String subject;
  final String lecturer;
  final String room;
  final String building;

  /// Day of the week, e.g. "Monday".
  final String day;

  /// "HH:MM" format, e.g. "09:00".
  final String startTime;

  /// "HH:MM" format, e.g. "09:50".
  final String endTime;

  final String notes;

  /// Hex colour string, e.g. "#4285F4".
  final String color;

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory Lecture.fromJson(Map<String, dynamic> json) => Lecture(
        id: json['id'] as String,
        subject: json['subject'] as String,
        lecturer: json['lecturer'] as String,
        room: json['room'] as String,
        building: json['building'] as String,
        day: json['day'] as String,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        notes: (json['notes'] as String?) ?? '',
        color: (json['color'] as String?) ?? '#4285F4',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'lecturer': lecturer,
        'room': room,
        'building': building,
        'day': day,
        'startTime': startTime,
        'endTime': endTime,
        'notes': notes,
        'color': color,
      };

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// The Flutter [Color] derived from the hex [color] string.
  Color get flutterColor => ColorUtils.fromHex(color);

  Lecture copyWith({
    String? id,
    String? subject,
    String? lecturer,
    String? room,
    String? building,
    String? day,
    String? startTime,
    String? endTime,
    String? notes,
    String? color,
  }) =>
      Lecture(
        id: id ?? this.id,
        subject: subject ?? this.subject,
        lecturer: lecturer ?? this.lecturer,
        room: room ?? this.room,
        building: building ?? this.building,
        day: day ?? this.day,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        notes: notes ?? this.notes,
        color: color ?? this.color,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Lecture && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
