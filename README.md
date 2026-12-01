# Bodies

Bodies is a native iOS workout tracker built with SwiftUI and SwiftData. It helps you plan routines, log workouts, and review training history.

## Contributors

Brooks Coleman

## Features

- **Home dashboard** with recent workout information, training activity, exercise progress, and muscles worked.
- **Routine planning** with a built-in exercise library, custom exercises, and reusable workout routines.
- **Active workout logging** for sets, weight, reps or timed exercises, notes, previous performance, and personal record feedback. Workouts can be minimized and resumed.
- **Workout history** with calendar views, workout details, summaries, and personal records.
- **Workout backups** through CSV export and import in Settings. Exact matches are skipped when importing. Routines and active workouts are not included in the export.
- **Customization** with selectable themes and weight units.
- **Apple Health profile import** for available profile details such as height, weight, and date of birth.

## Run the app

1. Open `Bodies/Bodies.xcodeproj` in Xcode.
2. Select the **Bodies** scheme and an iOS simulator or connected device.
3. Run the app.

The app targets iOS 26.0 and later. Apple Health profile import is available only on supported devices and requires granting the requested Health access.

## Project structure

App code is organized by feature under `Bodies/Bodies/Features`, with app-wide preferences, theming, and reusable views under `Bodies/Bodies/Shared`. See [ARCHITECTURE.md](ARCHITECTURE.md) for the folder map, data flow, and screen responsibilities.
