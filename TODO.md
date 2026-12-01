# Bodies feature backlog

Newest planned work appears first. Completed items below preserve the earlier backlog.

## Settings, progress, and visual polish — November 30, 2026

- [ ] **Add a personal records area and PR history.** Give users a dedicated place to view their PRs and explore past records over time.
- [x] **Import profile measurements from Apple Health.** Add HealthKit access for height, body weight, and age, with manual editing and locally saved values in Settings.
- [x] **Reorganize Settings.** Put Appearance and Routines near the top, group Health import with Body Stats, and keep the existing workout and history preferences.
- [x] **Keep the selected progress exercise across launches.** Start with a clear exercise prompt, remember the user's selection, and show that exercise's graph through its latest logged session.
- [x] **Reset Home navigation after leaving its tab.** Return to the Home dashboard rather than reopening a nested last-workout summary.
- [x] **Leave room to scroll above the minimized workout banner.** Apply the shared bottom margin to Settings, workout details, and the full workout-history list; preserve it on the workout summary.
- [x] **Match workout banners to each theme while preserving the glass material.** Tint the material with the theme's neutral background rather than its accent color.
- [x] **Reduce emphasis on Share Workout.** Use the summary surface color, primary text, and a theme-colored share icon.
- [x] **Apply the selected theme to the opening barbell animation.**
- [x] **Keep the original Dark theme after comparing alternate colors.** Remove the temporary accent and grayscale variants.

## Backup and swipe styling — November 21, 2026

- [ ] **Refine swipe-to-delete appearance.** Make the revealed action fill its rectangular row area instead of using the native floating rounded button. Defer custom swipe gestures until later.
- [x] **Use a consistent red tint for swipe-to-delete/remove actions across themes.**
- [x] **Import/export completed workout history as CSV.** Add Settings backup actions for restoring lifts during testing. Preserve workout dates, exercise modes, all sets and completion states, stored weights in pounds, and notes. Validate before importing, append without replacing existing data, and skip exact matches. Device file-picker and SwiftData round-trip verification remains required.

## Phone testing backlog — November 21, 2026

- [x] **Keep the active workout timer visible.** Preserve native navigation buttons and the full duration/exercise header at the top of the list, then swap navigation controls for a material banner with minimize, workout name, elapsed time, completion percentage, and Finish after scrolling past it.
- [x] **Improve numeric keyboard dismissal.** Keep the standard numeric keyboard without an accessory Done button. Dismiss by tapping unused space or checking a set; preserve select-all-on-focus behavior.
- [x] **Dismiss editing from unused screen space.** Tapping outside inputs and controls should close the keyboard without interfering with buttons, scrolling, or exercise gestures.
- [x] **Select input contents on focus.** Tapping a weight or reps field should select its existing value so typing replaces it.
- [x] **Improve set completion feedback.** Keep the green check, dismiss editing when checking a set, and add haptics plus a subtle row pulse that respects Reduce Motion. Previous performance excludes unchecked sets. Haptics still need device verification.
- [x] **Detect and celebrate workout personal records.** Track a new heaviest completed set (1+ reps) and a new highest single-set volume (weight × reps) for each weighted exercise. Celebrate from the set row and list both record types in the workout summary.
- [x] **Show workout completion progress.** Display checked sets versus total sets, with a progress bar or percentage that updates as sets are added, removed, checked, or unchecked.
- [x] **Automatically save routine set-count changes on finish.** When the exercise lineup is unchanged, update the source routine's planned set counts without prompting. Offer a setting to disable this; discarded workouts must not update routines. Preserve the existing exercise-change confirmation flow.
- [x] **Collapse and reorder exercises with a long press.** Use a dedicated compact overlay with a floating held row, animated neighboring rows, and edge scrolling. Keep the workout list mounted underneath and preserve entered values, completion state, and the moved exercise’s viewport anchor. Add light haptics on grab, slot changes, and release; haptics need device verification.
- [ ] **Resume workouts from the Lock Screen.** Investigate a Live Activity showing an ongoing workout and elapsed time, with a tap opening the active session. End it when the workout finishes or is discarded.
- [x] **Add a workout summary and sharing.** Show duration, completed exercises and sets, total weighted volume, personal records, and primary-muscle distribution after finishing. Provide a share action for posting to other apps/social media.
- [ ] **Add a muscle distribution body map.** Explore a front-and-back anatomy illustration that can highlight multiple muscle groups dynamically from the workout's completed exercises. Keep the current primary-muscle bar chart until a suitable reusable asset or renderable model is available.
- [ ] **Unify optional hints and tips.** Give contextual guidance consistent theme styling and a persistent Settings toggle, including existing swipe-action hints.
- [x] **Review structure and duplication before implementation.** Review recent teammate changes, the disabled Calendar tab and its duplicate implementation, shared set/input components, and ownership of view, view-model, and service logic.
- [x] **Fix duplicate catalog entries and remove the unused Calendar screen.** Keep one definition per exercise with the correct logging mode, repair previously seeded duplicates while preserving routine links, and retain the styled Home calendar.

- [x] **Clarify code organization before PR detection.** Separate Profile from full history, give shared preferences/theming and reorder state dedicated homes, extract active workout list/navigation responsibilities, and update architecture documentation. Full Xcode regression verification remains required.

## Earlier backlog

- [x] **Restore the Profile tab label and keep workout history.** In `HomeView`, replace the stacked History and Profile tab modifiers with one Profile tab. Keep the existing history and workout detail screens accessible there.
- [x] **Expand the built-in exercise catalog.** Add movements such as Push-Up, Chin-Up, Dip, and Reverse Crunch. Pull-Up and Hanging Leg Raise already exist. Verify that reseeding adds missing exercises without creating duplicates.
- [x] **Add exercise notes to workouts.** Add or swipe to remove individual exercise notes. Show the latest saved note as a hint and display written notes in workout history.
- [x] **Allow deleting a completed workout.** Add a swipe action with full swipe disabled and a confirmation naming the workout. Cancel should preserve it. Confirm should delete that session and its logged sets, and refresh history and any derived calendar or progress views.
- [x] **Show recent history on Profile.** Display the five most recent completed workouts and link to the full history when there are more.
- [x] **Create a Settings screen under Profile.** Open Settings from the gear button and persist preferences across launches.
  - [x] **History preview count:** Let users choose three, four, or five recent workouts. Default to five and apply the selection to the Profile preview.
  - [x] **Weight units:** Offer pounds (lb) and kilograms (kg). Treat existing weights as pounds and store weights in one consistent unit. Convert at entry and display boundaries, including previous performance and history. Apply the preference to progress charts when they are added.
  - [x] **Appearance:** Offer Light, Dark, Xcode, and alternate light palettes with previews in the theme picker.
- [x] **Put a workout calendar on Home.** Adapt Ryan's month grid from `origin/Ryans-Branch` (`44a5510`). Mark days with completed workouts and link each workout to its history detail.
- [x] **Show a year of workout activity on Profile.** Use a GitHub-style grid for the current calendar year, from January 1 to December 31, with one square per day and the theme accent for completed workout days.
- [x] **Offer to update the routine when finishing a workout.** Track the source routine and compare the final exercise lineup with the starting lineup. If an exercise was added, removed, or replaced, offer **Update Routine** or **Finish Without Updating**. Set-only edits, order-only changes, and exercise changes undone before finishing should leave the prompt hidden. If the source routine no longer exists, finish normally.
- [x] **Support reps-only bodyweight exercises.** Give exercises an explicit logging mode and carry it into workout records when starting a routine, adding an exercise, or replacing one. Hide weight entry for movements such as Push-Up, Pull-Up, and Hanging Leg Raise, and show reps-only results in history and previous performance. Preserve weighted variants, existing saved weights, and timed exercises such as Plank.

## Settings ideas for later

- **Rest timer:** Default duration and whether checking off a set starts the timer automatically.
- **Calendar week start:** Follow the device default or let users choose Sunday or Monday.
- **Expand backups:** Consider routines and active-workout backup in addition to completed-history CSV.
