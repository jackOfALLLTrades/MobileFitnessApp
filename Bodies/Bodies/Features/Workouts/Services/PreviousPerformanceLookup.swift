//
//  PreviousPerformanceLookup.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/5/26.
//

import Foundation

/// Resolves previous set values from the latest matching completed workout.
struct PreviousPerformanceLookup {
    func previousPerformances(
        for exercise: WorkoutExercise,
        setOrders: [Int],
        before session: WorkoutSession,
        in workoutSessions: [WorkoutSession],
        weightUnit: WorkoutWeightUnit = .pounds
    ) -> [Int: String] {
        guard let previousExercise = latestExercise(for: exercise, before: session, in: workoutSessions) else {
            return Dictionary(uniqueKeysWithValues: setOrders.map { ($0, "—") })
        }

        let previousSets = Dictionary(
            grouping: previousExercise.sets.sorted { $0.order < $1.order },
            by: \.order
        )

        return Dictionary(uniqueKeysWithValues: setOrders.map { order in
            let previousSet = previousSets[order]?.first(where: \.isCompleted)
            return (order, formatted(previousSet, for: exercise, unit: weightUnit))
        })
    }

    func previousNotes(
        for exercise: WorkoutExercise,
        before session: WorkoutSession,
        in workoutSessions: [WorkoutSession]
    ) -> String? {
        let earlierSessions = workoutSessions
            .filter { $0.isCompleted && $0.startDate < session.startDate }
            .sorted { $0.startDate > $1.startDate }

        for earlierSession in earlierSessions {
            for match in earlierSession.exercises where
                match.exerciseName.caseInsensitiveCompare(exercise.exerciseName) == .orderedSame {
                if let note = match.visibleNotes.last(where: {
                    !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }) {
                    return note.text
                }
            }
        }
        return nil
    }

    private func latestExercise(
        for exercise: WorkoutExercise,
        before session: WorkoutSession,
        in workoutSessions: [WorkoutSession]
    ) -> WorkoutExercise? {
        let previousSessions = workoutSessions
            .filter { $0.isCompleted && $0.startDate < session.startDate }
            .sorted { $0.startDate > $1.startDate }

        for previousSession in previousSessions {
            if let match = previousSession.exercises.first(where: {
                $0.exerciseName.caseInsensitiveCompare(exercise.exerciseName) == .orderedSame
            }) {
                return match
            }
        }

        return nil
    }

    private func formatted(
        _ previousSet: WorkoutSet?,
        for exercise: WorkoutExercise,
        unit: WorkoutWeightUnit
    ) -> String {
        guard let previousSet else { return "—" }

        if !exercise.loggingMode.showsWeight {
            guard let count = previousSet.reps else { return "—" }
            return exercise.loggingMode == .timed ? "\(count) sec" : "\(count) reps"
        }

        let weight = previousSet.weight.map {
            WorkoutWeightFormatter.string(from: $0, unit: unit)
        } ?? "—"
        let reps = previousSet.reps.map(String.init) ?? "—"

        guard previousSet.weight != nil || previousSet.reps != nil else { return "—" }
        return "\(weight) × \(reps)"
    }
}
