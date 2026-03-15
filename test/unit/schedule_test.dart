import 'package:flutter_test/flutter_test.dart';

import 'package:f_uni/core/utils/time_utils.dart';
import 'package:f_uni/data/models/lecture.dart';
import 'package:f_uni/data/models/schedule.dart';

void main() {
  // ---------------------------------------------------------------------------
  // TimeUtils
  // ---------------------------------------------------------------------------

  group('TimeUtils.toMinutes', () {
    test('parses 09:00 correctly', () {
      expect(TimeUtils.toMinutes('09:00'), 540);
    });

    test('parses 21:00 correctly', () {
      expect(TimeUtils.toMinutes('21:00'), 1260);
    });

    test('parses 13:30 correctly', () {
      expect(TimeUtils.toMinutes('13:30'), 810);
    });
  });

  group('TimeUtils.overlaps', () {
    test('non-overlapping slots return false', () {
      expect(TimeUtils.overlaps('09:00', '09:50', '10:00', '10:50'), false);
    });

    test('identical slots overlap', () {
      expect(TimeUtils.overlaps('10:00', '10:50', '10:00', '10:50'), true);
    });

    test('partially overlapping slots return true', () {
      expect(TimeUtils.overlaps('09:00', '10:00', '09:30', '10:30'), true);
    });

    test('adjacent slots (end == start) do not overlap', () {
      expect(TimeUtils.overlaps('09:00', '10:00', '10:00', '11:00'), false);
    });
  });

  group('TimeUtils.slotIndex', () {
    test('09:00 maps to index 0', () {
      expect(TimeUtils.slotIndex('09:00'), 0);
    });

    test('10:00 maps to index 1', () {
      expect(TimeUtils.slotIndex('10:00'), 1);
    });

    test('time before grid returns -1', () {
      expect(TimeUtils.slotIndex('08:00'), -1);
    });
  });

  // ---------------------------------------------------------------------------
  // Lecture model
  // ---------------------------------------------------------------------------

  group('Lecture fromJson', () {
    const raw = {
      'id': '1',
      'subject': 'Algorithms',
      'lecturer': 'Dr. Smith',
      'room': '204',
      'building': 'Engineering',
      'day': 'Monday',
      'startTime': '09:00',
      'endTime': '09:50',
      'notes': '',
      'color': '#4285F4',
    };

    test('parses all fields', () {
      final l = Lecture.fromJson(raw);
      expect(l.id, '1');
      expect(l.subject, 'Algorithms');
      expect(l.lecturer, 'Dr. Smith');
      expect(l.room, '204');
      expect(l.building, 'Engineering');
      expect(l.day, 'Monday');
      expect(l.startTime, '09:00');
      expect(l.endTime, '09:50');
      expect(l.notes, '');
      expect(l.color, '#4285F4');
    });

    test('round-trips through toJson', () {
      final l = Lecture.fromJson(raw);
      expect(Lecture.fromJson(l.toJson()), l);
    });

    test('uses default color when missing', () {
      final data = Map<String, dynamic>.from(raw)..remove('color');
      final l = Lecture.fromJson(data);
      expect(l.color, '#4285F4');
    });
  });

  // ---------------------------------------------------------------------------
  // Schedule model
  // ---------------------------------------------------------------------------

  group('Schedule fromJson', () {
    test('parses schedule list', () {
      final json = {
        'schedule': [
          {
            'id': '1',
            'subject': 'Math',
            'lecturer': 'Prof. A',
            'room': '101',
            'building': 'A',
            'day': 'Monday',
            'startTime': '09:00',
            'endTime': '09:50',
            'notes': '',
            'color': '#4285F4',
          },
        ],
      };
      final s = Schedule.fromJson(json);
      expect(s.lectures.length, 1);
      expect(s.lectures.first.subject, 'Math');
    });

    test('handles empty schedule', () {
      final s = Schedule.fromJson({'schedule': []});
      expect(s.lectures, isEmpty);
    });

    test('handles missing schedule key', () {
      final s = Schedule.fromJson({});
      expect(s.lectures, isEmpty);
    });

    test('round-trips through toJson', () {
      final original = Schedule.fromJson({
        'schedule': [
          {
            'id': '1',
            'subject': 'Math',
            'lecturer': 'Prof. A',
            'room': '101',
            'building': 'A',
            'day': 'Monday',
            'startTime': '09:00',
            'endTime': '09:50',
            'notes': '',
            'color': '#4285F4',
          }
        ]
      });
      final roundTripped = Schedule.fromJson(original.toJson());
      expect(roundTripped.lectures.length, original.lectures.length);
      expect(roundTripped.lectures.first.id, original.lectures.first.id);
    });
  });

  // ---------------------------------------------------------------------------
  // Conflict detection (pure logic extracted from provider)
  // ---------------------------------------------------------------------------

  group('Conflict detection', () {
    Lecture makeLecture(String id, String day, String start, String end) =>
        Lecture(
          id: id,
          subject: 'Sub $id',
          lecturer: 'Lec',
          room: '101',
          building: 'B',
          day: day,
          startTime: start,
          endTime: end,
          notes: '',
          color: '#4285F4',
        );

    Set<String> detectConflicts(List<Lecture> lectures) {
      final conflicting = <String>{};
      for (int i = 0; i < lectures.length; i++) {
        for (int j = i + 1; j < lectures.length; j++) {
          final a = lectures[i];
          final b = lectures[j];
          if (a.day == b.day &&
              TimeUtils.overlaps(
                  a.startTime, a.endTime, b.startTime, b.endTime)) {
            conflicting.add(a.id);
            conflicting.add(b.id);
          }
        }
      }
      return conflicting;
    }

    test('no conflict for different days', () {
      final lectures = [
        makeLecture('1', 'Monday', '09:00', '09:50'),
        makeLecture('2', 'Tuesday', '09:00', '09:50'),
      ];
      expect(detectConflicts(lectures), isEmpty);
    });

    test('no conflict for sequential same-day slots', () {
      final lectures = [
        makeLecture('1', 'Monday', '09:00', '09:50'),
        makeLecture('2', 'Monday', '10:00', '10:50'),
      ];
      expect(detectConflicts(lectures), isEmpty);
    });

    test('detects conflict for overlapping same-day slots', () {
      final lectures = [
        makeLecture('1', 'Monday', '09:00', '09:50'),
        makeLecture('2', 'Monday', '09:30', '10:20'),
      ];
      expect(detectConflicts(lectures), containsAll(['1', '2']));
    });

    test('three-way conflict marks all three', () {
      final lectures = [
        makeLecture('1', 'Monday', '09:00', '09:50'),
        makeLecture('2', 'Monday', '09:00', '09:50'),
        makeLecture('3', 'Monday', '09:00', '09:50'),
      ];
      expect(detectConflicts(lectures), containsAll(['1', '2', '3']));
    });
  });
}
