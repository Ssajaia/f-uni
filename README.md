# F Uni

**University Weekly Schedule Manager for Android**

F Uni is a Flutter Android application that lets students manage their weekly university schedule. All data is stored in a plain JSON file on the device — no database, no server, no cloud dependency.

---

## Features

- **Weekly timetable grid** — scrollable Mon–Sun × 09:00–21:00 view
- **Add / Edit / Delete lectures** — modal form with validation
- **Automatic conflict detection** — overlapping lectures highlighted in red
- **JSON import & backup** — carry your schedule anywhere
- **Filter by day or subject** — chip bar + search field
- **Light & dark theme** — follows system preference (Material 3)
- **Offline-first** — works entirely from a local JSON file

---

## Architecture

```
lib/
 ├── core/
 │    ├── constants/      # AppConstants (days, time slots, colours, dimensions)
 │    ├── theme/          # AppTheme (light / dark Material 3 themes)
 │    └── utils/          # TimeUtils, ColorUtils
 │
 ├── data/
 │    ├── models/         # Lecture, Schedule (plain Dart, JSON-serialisable)
 │    ├── repositories/   # ScheduleRepository (CRUD + import/backup)
 │    └── services/       # FileService (path_provider + dart:io)
 │
 ├── features/
 │    └── schedule/
 │          ├── controllers/  # ScheduleController (Riverpod AsyncNotifier)
 │          ├── screens/      # ScheduleScreen (root screen)
 │          └── widgets/      # TimetableGrid, LectureCard, FilterBar, …
 │
 └── main.dart           # Entry point, ProviderScope, MaterialApp
```

**State management:** [Riverpod](https://riverpod.dev) (`flutter_riverpod ^2.5`)  
**File I/O:** `path_provider` + `dart:io`  
**No database** is used at any layer.

---

## JSON Format

All schedule data lives in `<app-documents>/schedule.json`:

```json
{
  "schedule": [
    {
      "id": "uuid-v4",
      "subject": "Algorithms",
      "lecturer": "Dr. Smith",
      "room": "204",
      "building": "Engineering",
      "day": "Monday",
      "startTime": "09:00",
      "endTime": "09:50",
      "notes": "Bring textbook",
      "color": "#4285F4"
    }
  ]
}
```

**Valid days:** `Monday` `Tuesday` `Wednesday` `Thursday` `Friday` `Saturday` `Sunday`  
**Valid time slots:** `09:00` – `21:00` in 1-hour steps (50-min lecture + 10-min break)  
**Color:** any `#RRGGBB` hex string

---

## Editing schedule.json Manually

1. Connect the device via USB with Developer Options / File Transfer enabled.
2. Navigate to `Android/data/com.ssajaia.f_uni/files/` using a file manager.
3. Pull `schedule.json` to your PC, edit it, then push it back.
4. Tap the **⟳ Reload** button in the app (top-right) to pick up changes.

> On Android 11+ the `Android/data` path requires [ADB](https://developer.android.com/tools/adb):
> ```bash
> adb pull /sdcard/Android/data/com.ssajaia.f_uni/files/schedule.json ./schedule.json
> # edit …
> adb push ./schedule.json /sdcard/Android/data/com.ssajaia.f_uni/files/schedule.json
> ```

---

## Running the App

```bash
# 1. Install dependencies
flutter pub get

# 2. Connect an Android device or start an emulator
# 3. Run
flutter run
```

Minimum Android SDK: **21 (Android 5.0)**

---

## Building a Release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

For an App Bundle (Play Store):

```bash
flutter build appbundle --release
```

---

## Running Tests

```bash
# Unit + widget tests
flutter test

# Integration tests (requires connected device/emulator)
flutter test test/integration/app_test.dart
```

---

## Adding New Features

1. **New model field** — add to `Lecture`, update `fromJson`/`toJson`, update the form in `LectureFormDialog`.
2. **New screen** — add under `lib/features/<name>/screens/`, register a route or push from `ScheduleScreen`.
3. **New provider** — add a `Provider`/`NotifierProvider` in the relevant controller file and consume with `ref.watch`.
4. **Persistent setting** — add a `StateProvider` in `controllers/` and optionally persist to a `settings.json` via a new `SettingsRepository` following the same pattern as `ScheduleRepository`.

---

## Folder Overview

| Path | Purpose |
|---|---|
| `lib/core/constants/app_constants.dart` | Single source of truth for time slots, day names, dimensions |
| `lib/core/theme/app_theme.dart` | Material 3 light + dark theme definitions |
| `lib/data/models/` | Pure data classes, no Flutter imports |
| `lib/data/services/file_service.dart` | All `dart:io` file access isolated here |
| `lib/data/repositories/schedule_repository.dart` | CRUD over `Schedule`, calls `FileService` |
| `lib/features/schedule/controllers/` | Riverpod providers + `ScheduleController` |
| `lib/features/schedule/widgets/timetable_grid.dart` | Main timetable layout |
| `assets/data/default_schedule.json` | Seed data loaded on first launch |

---

## Repository

[github.com/ssajaia/f-uni](https://github.com/ssajaia/f-uni)

---

## License

MIT — see [LICENSE](LICENSE).
