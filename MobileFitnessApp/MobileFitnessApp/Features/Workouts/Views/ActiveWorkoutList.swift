//
//  ActiveWorkoutList.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData

/// Workout metrics, exercise sections, and bottom actions; navigation stays with the screen.
struct ActiveWorkoutList: View {
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    let session: WorkoutSession
    let editor: ActiveWorkoutViewModel
    let workoutSessions: [WorkoutSession]
    let onAddExercise: () -> Void
    let onSettings: () -> Void
    let onDiscard: () -> Void
    let onReorderExercises: () -> Void
    let onReplaceExercise: (WorkoutExercise) -> Void
    let onDeleteExercise: (WorkoutExercise) -> Void
    let onQuickReorder: (WorkoutExercise, CGPoint) -> Void
    let onQuickReorderEnd: () -> Void
    let onHeaderFrameChange: (PersistentIdentifier, CGRect) -> Void
    let onPersonalRecord: ([PersonalRecordAchievement]) -> Void

    private var orderedExercises: [WorkoutExercise] {
        session.exercises.sorted { $0.order < $1.order }
    }

    var body: some View {
        List {
            Section {
                WorkoutMetricsHeader(startDate: session.startDate, exerciseCount: orderedExercises.count)
                    .listRowSeparator(.hidden)
                    .themeListRow()
            }
            ForEach(orderedExercises) { exercise in
                exerciseSection(for: exercise)
            }
            Section {
                Text("Sets can be removed by swiping left.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .themeListRow()
            }
            WorkoutActionsView(
                onAddExercise: onAddExercise,
                onSettings: onSettings,
                onDiscard: onDiscard
            )
        }
    }

    private func exerciseSection(for exercise: WorkoutExercise) -> WorkoutExerciseSection {
        WorkoutExerciseSection(
            exercise: exercise,
            previousNote: exercise.visibleNotes.isEmpty
                || exercise.visibleNotes.first?.text.isEmpty == true
                ? previousNotes(for: exercise) : nil,
            noteBinding: { editor.noteBinding(for: $0, in: exercise) },
            onAddNote: { text in editor.addNote(to: exercise, text: text) },
            onRemoveNote: { editor.removeNote($0, from: exercise) },
            previousPerformance: { setOrder in
                PreviousPerformanceLookup().previousPerformance(
                    for: exercise,
                    setOrder: setOrder,
                    before: session,
                    in: workoutSessions,
                    weightUnit: weightUnit
                )
            },
            weightBinding: { workoutSet in
                editor.weightBinding(for: workoutSet, unit: weightUnit)
            },
            repsBinding: { workoutSet in
                editor.repsBinding(for: workoutSet)
            },
            onToggleCompleted: { workoutSet in
                editor.toggleCompleted(
                    workoutSet,
                    exercise: exercise,
                    in: session,
                    previousSessions: workoutSessions
                )
            },
            onPersonalRecord: onPersonalRecord,
            onRemoveSet: { workoutSet in
                editor.removeSet(workoutSet, from: exercise)
            },
            onAddSet: {
                editor.addSet(to: exercise)
            },
            onQuickReorder: { location in
                onQuickReorder(exercise, location)
            },
            onQuickReorderEnd: onQuickReorderEnd,
            onHeaderFrameChange: { frame in
                onHeaderFrameChange(exercise.persistentModelID, frame)
            },
            onReorderExercises: {
                onReorderExercises()
            },
            onReplaceExercise: {
                onReplaceExercise(exercise)
            },
            onDeleteExercise: {
                onDeleteExercise(exercise)
            }
        )
    }

    private func previousNotes(for exercise: WorkoutExercise) -> String? {
        PreviousPerformanceLookup().previousNotes(
            for: exercise,
            before: session,
            in: workoutSessions
        )
    }

}
