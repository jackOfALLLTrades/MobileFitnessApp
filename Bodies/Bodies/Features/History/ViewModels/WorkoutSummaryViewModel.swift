//
//  WorkoutSummaryViewModel.swift
//  Bodies
//
//  Created by Brooks Coleman on 12/1/26.
//

import Foundation
import SwiftData

struct SummaryMuscleGroup: Identifiable {
    let name: String
    let completedSets: Int

    var id: String { name }
}

struct WorkoutSummaryMetrics {
    let completedExercises: Int
    let completedSets: Int
    let weightedVolume: Double
    let duration: String
    let muscleGroups: [SummaryMuscleGroup]
    let personalRecords: [PersonalRecordAchievement]
}

/// Builds the workout-specific values shown in the summary and share card.
struct WorkoutSummaryViewModel {
    func metrics(
        for session: WorkoutSession,
        catalog: [Exercise],
        completedSessions: [WorkoutSession]
    ) -> WorkoutSummaryMetrics {
        let exercisesWithSets = session.exercises.filter { exercise in
            exercise.sets.contains(where: \.isCompleted)
        }
        let completedSetCount = session.exercises
            .flatMap(\.sets)
            .filter(\.isCompleted)
            .count

        var muscleSetCounts: [String: Int] = [:]
        var muscleGroupByExercise: [String: String] = [:]
        for exercise in catalog where muscleGroupByExercise[exercise.name.lowercased()] == nil {
            muscleGroupByExercise[exercise.name.lowercased()] = exercise.muscleGroup
        }

        for exercise in session.exercises {
            let setCount = exercise.sets.filter(\.isCompleted).count
            guard setCount > 0 else { continue }
            let group = muscleGroupByExercise[exercise.exerciseName.lowercased()] ?? "Other"
            muscleSetCounts[group, default: 0] += setCount
        }

        let previousSessions = completedSessions.filter {
            $0.persistentModelID != session.persistentModelID
                && $0.startDate < session.startDate
        }
        let recordDetector = PersonalRecordDetector()
        let records = recordDetector.achievements(
            forCompletedSession: session,
            previousSessions: previousSessions
        )

        return WorkoutSummaryMetrics(
            completedExercises: exercisesWithSets.count,
            completedSets: completedSetCount,
            weightedVolume: recordDetector.completedWeightedVolume(in: session),
            duration: WorkoutDurationFormatter.string(
                since: session.startDate,
                now: session.endDate ?? session.startDate
            ),
            muscleGroups: muscleSetCounts.keys.sorted().map {
                SummaryMuscleGroup(name: $0, completedSets: muscleSetCounts[$0] ?? 0)
            },
            personalRecords: records
        )
    }
}
