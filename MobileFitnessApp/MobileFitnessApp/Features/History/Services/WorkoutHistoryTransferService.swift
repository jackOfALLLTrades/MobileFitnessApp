//
//  WorkoutHistoryTransferService.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation
import SwiftData

/// Imports append history only. A separate context keeps a failed import away from live edits.
@MainActor
struct WorkoutHistoryTransferService {
    let container: ModelContainer

    struct ImportResult {
        let imported: Int
        let skipped: Int
    }

    func exportCSV() throws -> String {
        let context = ModelContext(container)
        let sessions = try completedSessions(in: context)
        return try WorkoutHistoryCSV.encode(sessions.map(snapshot))
    }

    func importCSV(_ csv: String) throws -> ImportResult {
        // Validate every record before creating any SwiftData objects.
        let workouts = try WorkoutHistoryCSV.decode(csv)
        let context = ModelContext(container)
        context.autosaveEnabled = false
        var fingerprints = Set(try completedSessions(in: context).map {
            try WorkoutHistoryCSV.encode([snapshot($0)])
        })
        var imported = 0, skipped = 0
        do {
            for workout in workouts {
                let fingerprint = try WorkoutHistoryCSV.encode([workout])
                guard fingerprints.insert(fingerprint).inserted else { skipped += 1; continue }
                let session = WorkoutSession(name: workout.name, startDate: workout.start)
                session.endDate = workout.end
                session.isCompleted = true
                context.insert(session)
                for archivedExercise in workout.exercises {
                    let exercise = WorkoutExercise(
                        exerciseName: archivedExercise.name,
                        order: archivedExercise.order,
                        loggingMode: ExerciseLoggingMode(rawValue: archivedExercise.loggingMode)
                    )
                    exercise.noteEntries = archivedExercise.notes.map { WorkoutExerciseNote(text: $0) }
                    exercise.session = session
                    context.insert(exercise)
                    for archivedSet in archivedExercise.sets {
                        let set = WorkoutSet(weight: archivedSet.weight, reps: archivedSet.reps, order: archivedSet.order)
                        set.isCompleted = archivedSet.completed
                        set.workoutExercise = exercise
                        context.insert(set)
                    }
                }
                imported += 1
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        return ImportResult(imported: imported, skipped: skipped)
    }

    private func completedSessions(in context: ModelContext) throws -> [WorkoutSession] {
        try context.fetch(FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted },
            sortBy: [SortDescriptor(\WorkoutSession.startDate)]
        ))
    }

    private func snapshot(_ session: WorkoutSession) -> ArchivedWorkout {
        ArchivedWorkout(
            name: session.name, start: session.startDate, end: session.endDate,
            exercises: session.exercises.sorted { $0.order < $1.order }.map { exercise in
                ArchivedWorkout.Exercise(
                    order: exercise.order, name: exercise.exerciseName,
                    loggingMode: exercise.loggingMode.rawValue,
                    notes: exercise.visibleNotes.map(\.text),
                    sets: exercise.sets.sorted { $0.order < $1.order }.map { set in
                        .init(order: set.order, weight: set.weight, reps: set.reps, completed: set.isCompleted)
                    }
                )
            }
        )
    }
}
