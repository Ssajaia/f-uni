import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:f_uni/core/theme/app_theme.dart';
import 'package:f_uni/data/models/lecture.dart';
import 'package:f_uni/features/schedule/widgets/conflict_banner.dart';
import 'package:f_uni/features/schedule/widgets/lecture_card.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _wrap(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );

const _lecture = Lecture(
  id: '1',
  subject: 'Algorithms',
  lecturer: 'Dr. Smith',
  room: '204',
  building: 'Engineering',
  day: 'Monday',
  startTime: '09:00',
  endTime: '09:50',
  notes: 'Bring textbook',
  color: '#4285F4',
);

// ---------------------------------------------------------------------------
// LectureCard
// ---------------------------------------------------------------------------

void main() {
  group('LectureCard', () {
    testWidgets('renders subject text', (tester) async {
      await tester.pumpWidget(_wrap(
        LectureCard(
          lecture: _lecture,
          isConflicting: false,
          onTap: () {},
          onEdit: () {},
          onDelete: () {},
        ),
      ));

      expect(find.text('Algorithms'), findsOneWidget);
    });

    testWidgets('renders lecturer', (tester) async {
      await tester.pumpWidget(_wrap(
        LectureCard(
          lecture: _lecture,
          isConflicting: false,
          onTap: () {},
          onEdit: () {},
          onDelete: () {},
        ),
      ));

      expect(find.text('Dr. Smith'), findsOneWidget);
    });

    testWidgets('shows warning icon when conflicting', (tester) async {
      await tester.pumpWidget(_wrap(
        LectureCard(
          lecture: _lecture,
          isConflicting: true,
          onTap: () {},
          onEdit: () {},
          onDelete: () {},
        ),
      ));

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('no warning icon when not conflicting', (tester) async {
      await tester.pumpWidget(_wrap(
        LectureCard(
          lecture: _lecture,
          isConflicting: false,
          onTap: () {},
          onEdit: () {},
          onDelete: () {},
        ),
      ));

      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(_wrap(
        LectureCard(
          lecture: _lecture,
          isConflicting: false,
          onTap: () => tapped = true,
          onEdit: () {},
          onDelete: () {},
        ),
      ));

      await tester.tap(find.byType(LectureCard));
      expect(tapped, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // ConflictBanner
  // ---------------------------------------------------------------------------

  group('ConflictBanner', () {
    testWidgets('displays conflict count', (tester) async {
      await tester.pumpWidget(_wrap(const ConflictBanner(count: 3)));
      expect(find.textContaining('3'), findsOneWidget);
    });

    testWidgets('shows warning icon', (tester) async {
      await tester.pumpWidget(_wrap(const ConflictBanner(count: 2)));
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });
  });
}
