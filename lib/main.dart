import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/schedule/screens/schedule_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // ProviderScope is required at the root for Riverpod to work.
    const ProviderScope(child: FUniApp()),
  );
}

/// Root widget for F Uni.
///
/// Follows system theme by default (ThemeMode.system).
/// Material 3 is enabled in [AppTheme.light] / [AppTheme.dark].
class FUniApp extends StatelessWidget {
  const FUniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F Uni',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const ScheduleScreen(),
    );
  }
}
