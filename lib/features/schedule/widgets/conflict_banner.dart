import 'package:flutter/material.dart';

/// Displays a dismissible warning banner when schedule conflicts are detected.
class ConflictBanner extends StatelessWidget {
  const ConflictBanner({super.key, required this.count});

  /// Number of conflicting lectures.
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Schedule conflict detected: $count lectures overlap',
      child: Container(
        width: double.infinity,
        color: const Color(0xFFD32F2F),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Schedule conflict detected – $count lectures overlap',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
