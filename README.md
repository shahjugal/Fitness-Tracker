# Fitness Tracker

Clean-room solo workout tracker built with **Flutter 3.50.3 / Dart 3.14.3** following the `flutter-guidelines` enterprise architecture.

> **Scope:** Workout logging (sets/reps/weight/RPE/type, rest timer, undo/redo), exercise library, routines, workout history & PR/volume charts, body measurements & trend charts, and local settings. **No social feed or sharing features.**

## Architecture
- **Feature-first Strict Clean Architecture** (`domain` / `data` / `presentation`) across `exercises`, `routines`, `workout_log`, `history`, `body_measurements`, and `settings`.
- **Pure-Dart `domain/`** with Dart 3 `extension type` IDs, `sealed Result<S, F>`, `Failure`, `UseCase`, and reversible `UndoableCommand` + `CommandHistory`.
- **Swappable Repositories via DI (`get_it` + `injectable`)**:
  - `@Environment('mock')` → deterministic in-memory `*LocalRepository` (runs backend-free!)
  - `@Environment('dev' | 'staging' | 'prod')` → offline-first **Drift SQLite** `*RepositoryImpl`
- **Cross-Platform Adapters** (`lib/core/storage/`): `PreferencesService`, `SecureStorageService` (conditional `stub`/`io`/`web`), and `drift_flutter` ready for future iOS/Web/Desktop expansion (`flutter create --platforms=ios,web,windows .`).
- **Decoupled Theming** (`lib/app/theme/`): private palettes, `AppColorTokens` + `AppSpacingTokens`, `ThemeRegistry` (`Athletic Blue`, `Emerald Pulse`, `High Contrast` × Light/Dark), and `ThemeCubit`. Zero raw hex colors or `Brightness.dark` checks in `lib/features/`.
- **Adaptive Shell** (`lib/app/adaptive/`): `AdaptiveShellResolver` switching between `NavigationBar` (phones) and `NavigationRail` (tablets/desktop/web).
- **Experiments / Feature Flags** (`lib/core/experiments/`): `LocalExperimentService` (`mock`/tests) and `FirebaseExperimentService` (`firebase_remote_config` in `dev`/`staging`/`prod`, gracefully falling back to defaults until `google-services.json` is added via `flutterfire configure`).

## Run Commands
```bash
# Backend-free seeded local mode (default lib/main.dart)
flutter run -t lib/main_mock.dart

# Drift SQLite persistent modes (with Firebase Remote Config when configured)
flutter run -t lib/main_dev.dart
flutter run -t lib/main_staging.dart
flutter run -t lib/main_prod.dart
```

## Verification & Option D Testing
```bash
flutter gen-l10n
dart run build_runner build
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage
flutter test --update-goldens # refresh alchemist baselines

# Option D E2E suites
flutter test integration_test/app_test.dart
patrol test -t patrol_test/app_test.dart
maestro test e2e/maestro/workout_smoke.yaml
```

## Note on Flutter 3.50.3 `material.dart` Transition
`analysis_options.yaml` ignores `migrate_design_widgets` and `deprecated_member_use` temporarily because Flutter 3.50 deprecates `package:flutter/material.dart` in favor of `package:material_ui/material_ui.dart`, while `alchemist 0.14.0` expects `package:flutter/material.dart`.

## Firebase Setup (Optional Activation)
`FirebaseExperimentService` is wired in `dev`/`staging`/`prod`. To connect a live Firebase project for Remote Config / A/B testing:
1. Run `flutterfire configure` inside this project directory to generate `android/app/google-services.json` and `lib/firebase_options.dart`.
2. Flip `ENABLE_FIREBASE_EXPERIMENTS=true` (already enabled in `.env.dev`, `.env.staging`, `.env.prod`).
