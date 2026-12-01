# Bodies architecture

## Core concepts and data flow

- **Exercise** is a library movement with a name, muscle group, logging mode, and built-in status.
- **Routine** is a reusable workout blueprint. **RoutineExercise** links a library exercise to a routine with an order and planned set count.
- **WorkoutSession** records an actual workout, active or completed. It retains its source routine and starting exercise names for routine synchronization.
- **WorkoutExercise** snapshots an exercise name and logging mode for that session. It owns notes and logged **WorkoutSets**.
- **WorkoutSet** stores order, weight, reps (or seconds for timed exercises), and completion.

Starting a routine creates session snapshots and the planned sets. Editing a routine does not rewrite existing workouts. Finishing marks a session completed and sets its end date; discarding deletes the session and its dependent workout records. Minimizing affects presentation only. The latest unfinished workout can be restored on launch.

Weights are stored in pounds. `WorkoutWeightUnit` converts at input and display boundaries; `WorkoutWeightFormatter` formats the result. Stored SwiftData entity names and preference key strings are unchanged by the November 21 organization cleanup.

## Folder map

Paths below are relative to `Bodies/Bodies`.

| Folder | Responsibility |
| --- | --- |
| `App` | Entry point, SwiftData container, app-wide tabs, workout presentation |
| `App/Views` | Launch presentation, including the splash animation |
| `Features/Home/Views` | Home screen, dashboard sections, weekly statistics, exercise progress, and muscle summary |
| `Features/Home/Services` | Home dashboard calculations |
| `Features/Exercises/Models` | Exercise records and logging modes |
| `Features/Exercises/Data` | Built-in exercise catalog, muscle mappings, and external catalog identifiers |
| `Features/Exercises/Services` | Search/grouping and external exercise-info lookup |
| `Features/Exercises/Views` | Exercise library, selection, creation, and detail screens |
| `Features/Exercises/ViewModels` | Draft selection and asynchronous exercise-info loading state |
| `Features/Routines` | Blueprint models, routine list, editor views, and draft editing state |
| `Features/Workouts/Models` | Session records, exercise snapshots, sets, and weight units |
| `Features/Workouts/Views` | Active workout UI, keyboard bridges, banners, and reorder overlay |
| `Features/Workouts/ViewModels` | Workout input/editing state and independent reorder interaction state |
| `Features/Workouts/Services` | Session persistence, routine synchronization, previous-performance lookup, and formatting |
| `Features/History/Models` | Portable workout backup snapshots, independent of SwiftData |
| `Features/History/Services` | Versioned CSV encoding/validation and isolated history import/export |
| `Features/History/Views` | History dashboard, annual and monthly calendars, full history, workout detail, shared rows, and deletion dialogs |
| `Features/History/ViewModels` | Confirmed-deletion state and workout-summary metric derivation |
| `Features/Settings/Views` | Settings screen, first-run onboarding, theme picker/editor, and developer controls |
| `Features/Settings/Services` | Debug-only demo history operations |
| `Shared/Preferences` | Persistent preference keys and defaults |
| `Shared/Theming` | Theme palettes and view modifiers |
| `Shared/Views` | Components and environment values used by multiple features |

`WorkoutSessionManager` remains at the Workouts feature root: it coordinates that feature's app-wide lifecycle rather than representing a particular screen or database record.

## Screen ownership

### App and Home

`BodiesApp` registers the model container, creates the session manager, applies appearance, and presents the splash over `AppLaunchView`. `AppLaunchView` routes first-run profile setup to `OnboardingView` and normal use to `AppRootView`. `AppRootView` owns the Home, Workout, and History tabs, minimized workout banners, and full-screen active workout presentation. `HomeView` owns the Home navigation stack and composes `HomeDashboardSections`.

`HomeDashboardSections` presents the latest workout, weekly statistics, exercise progress, and muscles worked. The monthly workout calendar lives with the History feature as `WorkoutCalendarSections`.

`TabScrollMarginEnvironment` defines the shared bottom-scroll-margin environment value. The app root supplies it to tab content so lists can accommodate a minimized workout banner.

### History

`HistoryDashboardView` owns the History navigation stack, annual activity calendar, recent-workout preview, Settings link, and link to full history. Its query fetches up to the maximum preview count plus one so it can determine whether to show the full-history link. `AnnualWorkoutCalendarView` and `WorkoutCalendarSections` provide the annual and monthly activity calendars.

`WorkoutHistoryView` owns the full completed-workout list. It is pushed within the existing History navigation stack.

The dashboard preview and full list use `WorkoutHistoryRows` for links, empty state, and swipe actions, plus `WorkoutDeletionModifier` for confirmation and error presentation. `WorkoutHistoryViewModel` holds the selected workout and deletion presentation state, then performs confirmed deletion through the session service. `WorkoutSummaryViewModel` derives duration, completion counts, volume, muscle distribution, and personal records; `WorkoutSummaryView` renders and shares those values. `WorkoutDetailView` presents checked sets and saved notes for a completed workout.

### Active workout

- `ActiveWorkoutView` obtains the model context and constructs a private content view with a persistent editor.
- The content view coordinates sheets, confirmations, lifecycle actions, scroll restoration, and integration with the reorder overlay.
- `ActiveWorkoutList` composes metrics, exercise sections, previous-performance display, and bottom actions. It sends navigation requests back to the screen and editing actions to the editor.
- `ActiveWorkoutViewModel` owns weight/reps drafts, parsing, notes, exercise/set mutations, and saving. SwiftUI bindings intentionally make it a presentation-layer type.
- `WorkoutExerciseSection` displays an exercise's header, notes, sets, and actions. Its long-press gesture reports drag locations while retaining the initiating touch.
- `WorkoutSetRow` owns completion feedback and set-column composition. `WorkoutNumberField` owns numeric field styling and its private UIKit bridge, including select-all-on-focus behavior. `WorkoutKeyboardDismissal` observes background taps without consuming control actions.
- `WorkoutMetricsHeader` is the scrolling duration/exercise-count header.
- `ActiveWorkoutNavigation` preserves native toolbar controls and a constant navigation-bar layout. It overlays `ActiveWorkoutBanner` when scrolled; this is distinct from `MinimizedWorkoutBanner`, which reopens a minimized session from the tabs.

### Reordering

`WorkoutReorderViewModel` owns only the draft exercise order and interaction state: pointer position, held-row offset, slot matching, edge scrolling, settling, and haptic events. It does not save or change workout models.

`WorkoutReorderOverlay` renders a compact canvas over the intact workout list. The floating exercise follows the finger; neighboring rows animate into slots. Its background covers safe areas. The original header retains the gesture because the overlay does not intercept touches.

On release, the screen sends the final draft order to `ActiveWorkoutViewModel`, restores the moved exercise's viewport anchor underneath the overlay, then fades the overlay away. The existing `ReorderExercisesView` sheet remains available from exercise menus and is shared with the routine editor.

## Editing and persistence

`WorkoutSessionManager` owns the active-session reference and minimized state. It delegates creation, finish, deletion, and restoration to `WorkoutSessionService`, updating app state only after successful persistence. The manager's `discardWorkout` action uses the service's neutral `deleteSession` operation; completed history deletion uses that same operation.

When finishing a workout:

- If exercise names match both the session's starting lineup and the current source routine, the enabled-by-default **Save Routine Set Counts** preference updates planned set counts without an additional routine-update prompt. Routine order is preserved.
- Added, removed, or replaced exercises retain the existing **Update Routine** / **Finish Without Updating** choice when the service can resolve the final lineup.
- Explicit routine updates apply the final order and set counts to retained and new links.
- Missing/deleted source routines are skipped. Discarding never synchronizes routine changes.

`RoutineEditorViewModel` owns an uncommitted name, selection, and planned-set rows. `RoutineEditorView` owns navigation and dismisses only after saving succeeds. `RoutineListView` starts sessions through the manager.

`ExerciseSelectionViewModel` owns draft selection and search/sort preferences. `ExerciseSelectionView` owns picker presentation, committing selection, and library deletion. `ExerciseInfoViewModel` owns the exercise-info request state and maps lookup failures to user-facing messages; `ExerciseInfoView` renders loading, success, and failure states. `ExerciseBrowser` shares search and grouping logic. Related small browsing types stay in that helper's file.

`PreviousPerformanceLookup` reads supplied history without fetching or saving. It uses the latest earlier completed session containing the exercise; a missing or unchecked set at the requested order displays a dash. Notes are looked up separately.

## Preferences, themes, and developer tools

`AppPreferences` owns stable storage keys and history-preview defaults; it is independent of `SettingsView`. Settings is a dedicated feature reachable from the History tab and active workouts.

`OnboardingView` collects the initial profile details and theme-related preferences during first launch. It is presented by `AppLaunchView`, not from the Settings screen.

`BodiesTheme` defines palettes and color schemes. `ThemeModifiers` applies themed backgrounds, rows, and back buttons. These are shared presentation helpers, not workout business logic.

`DeveloperHistorySection` contains debug controls and confirmation UI. `DeveloperWorkoutHistory` contains demo workout history and routine generation, clearing, and persistence. It reuses the built-in exercise records and skips routines whose names already exist. Both are compiled only in DEBUG builds.

## Workout history backup

Settings embeds `WorkoutHistoryTransferSection`, which uses the system file exporter/importer for UTF-8 CSV files. `WorkoutHistoryTransferService` fetches completed sessions, maps them to `ArchivedWorkout` snapshots, and imports with a separate model context and a single save. Validation finishes before insertion; failed saves roll back only the import context. The active session, routines, and library are not changed.

`WorkoutHistoryCSV` owns the version-1 schema and quoting rules. Each set is a row with repeated workout/exercise metadata. Empty sessions and exercises also have rows. Dates use UTC ISO 8601 with fractional seconds; weights are pounds, independent of display units; notes are a JSON string array inside an escaped CSV field. Reps-only and timed logging modes, unchecked sets, and empty values are retained.

Imports append completed history. A canonical single-workout CSV fingerprint skips exact content matches in existing history and within the file. Changed workouts are imported as additional records; imports do not overwrite existing records. Restored sessions do not link to source routines. The importer accepts Bodies exports, not arbitrary CSV layouts from other apps. Save an export outside the app's container before deleting/reinstalling Bodies. Existing deleted workouts cannot be reconstructed by this feature.

## Naming and extraction conventions

- Domain records use nouns: `Exercise`, `Routine`, `WorkoutSession`, `WorkoutExercise`, `WorkoutSet`.
- Use **routine** for a blueprint and **workout/session** for an attempt.
- Screens end in `View`; components can use a meaningful role such as `Row`, `Section`, `Header`, `Banner`, `Overlay`, or `Layout`.
- Editors supporting both creation and updates use `Editor`, not `Create`.
- View models own editing or interaction state; services own persistence or a clearly scoped lookup/formatting responsibility. Navigation and dialogs stay in the presentation layer.
- Keep feature components in their feature. Use Shared for app-wide concerns or code used across features.
- Match filenames to their primary type. Small, tightly related supporting types and private UIKit coordinators can remain together.
- Extract a clear responsibility or shared behavior, rather than splitting solely to meet a line-count target. Keep SwiftUI expressions small enough for reliable type checking.
- Preserve the seven-line Swift header and original authorship when moving files; use meaningful `// MARK: -` sections in larger files. See `AGENTS.md`.

## Earlier alpha schema change

An earlier cleanup renamed SwiftData entity `SessionExercise` to `WorkoutExercise` and the set relationship `sessionExercise` to `workoutExercise`. That earlier change supplied no migration. Older development installs may require a local data reset. The November 21 file organization cleanup introduces no further entity or stored-property renames and does not require a data reset.

## Verification

Run `Scripts/test-workout-history-csv.sh` for standalone CSV round-trip and malformed-input checks. In Xcode, export a workout, import it into an empty test install, then import it again to verify exact matches are skipped. Confirm dates, notes, weights in both display units, timed/bodyweight sets, and completion states.

Build and run in Xcode with an iOS 26 destination. Syntax parsing alone does not verify SwiftUI types, SwiftData schema loading, navigation, or gestures.

Check History preview counts, full history navigation, calendar-to-detail links, deletion confirmation/cancel, and theme changes. Check routine creation/editing, starting with planned set counts, numeric entry and completion feedback, notes, replacement/deletion, both reorder paths, minimize/reopen, finish/discard, and restoration after relaunch. Test automatic set-count synchronization both enabled and disabled. On a phone, verify grab, slot-change, release, and set-completion haptics.
