//
//  PersonalRecordDetector.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/30/26.
//

import Foundation
import SwiftData

enum PersonalRecordKind: String, Hashable {
    case oneRepMax = "One Rep Max"
    case setVolume = "Set Volume"
}

struct PersonalRecordAchievement: Identifiable, Equatable {
    let id: UUID
    let exerciseName: String
    let kind: PersonalRecordKind
    let weightInPounds: Double
    let reps: Int

    init(
        exerciseName: String,
        kind: PersonalRecordKind,
        weightInPounds: Double,
        reps: Int
    ) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.kind = kind
        self.weightInPounds = weightInPounds
        self.reps = reps
    }

    var recordValue: Double {
        switch kind {
        case .oneRepMax: weightInPounds
        case .setVolume: weightInPounds * Double(reps)
        }
    }

    func formattedResult(for unit: WorkoutWeightUnit) -> String {
        let weight = WorkoutWeightFormatter.string(from: weightInPounds, unit: unit)
        return "\(weight) \(unit.rawValue) × \(reps) reps"
    }
}

struct PersonalRecordCelebration: Identifiable {
    let id = UUID()
    let achievements: [PersonalRecordAchievement]
}

struct PersonalRecordDetector {
    func newAchievements(
        for set: WorkoutSet,
        exercise: WorkoutExercise,
        in session: WorkoutSession,
        previousSessions: [WorkoutSession]
    ) -> [PersonalRecordAchievement] {
        guard exercise.loggingMode.showsWeight,
              let weight = set.weight,
              weight > 0,
              let reps = set.reps,
              reps > 0 else { return [] }

        let priorSessions = previousSessions.filter {
            $0.isCompleted
                && $0.persistentModelID != session.persistentModelID
                && $0.startDate < session.startDate
        }
        let priorSets = sets(for: exercise.exerciseName, in: priorSessions)
        let completedSetsThisWorkout = sets(for: exercise.exerciseName, in: [session])
            .filter { $0.persistentModelID != set.persistentModelID }
        let comparisonSets = priorSets + completedSetsThisWorkout

        var achievements: [PersonalRecordAchievement] = []
        let previousHeaviestWeight = comparisonSets.compactMap(\.weight).max() ?? 0
        if weight > previousHeaviestWeight {
            achievements.append(
                PersonalRecordAchievement(
                    exerciseName: exercise.exerciseName,
                    kind: .oneRepMax,
                    weightInPounds: weight,
                    reps: reps
                )
            )
        }

        let currentSetVolume = weight * Double(reps)
        let previousBestSetVolume = comparisonSets
            .compactMap { setVolume($0) }
            .max() ?? 0
        if currentSetVolume > previousBestSetVolume {
            achievements.append(
                PersonalRecordAchievement(
                    exerciseName: exercise.exerciseName,
                    kind: .setVolume,
                    weightInPounds: weight,
                    reps: reps
                )
            )
        }

        return achievements
    }

    func achievements(
        forCompletedSession session: WorkoutSession,
        previousSessions: [WorkoutSession]
    ) -> [PersonalRecordAchievement] {
        let priorSessions = previousSessions.filter {
            $0.isCompleted
                && $0.persistentModelID != session.persistentModelID
                && $0.startDate < session.startDate
        }
        var seenNames = Set<String>()
        var achievements: [PersonalRecordAchievement] = []

        for exercise in session.exercises where exercise.loggingMode.showsWeight {
            guard seenNames.insert(exercise.exerciseName.lowercased()).inserted else { continue }

            let currentSets = sets(for: exercise.exerciseName, in: [session])
            guard !currentSets.isEmpty else { continue }
            let previousSets = sets(for: exercise.exerciseName, in: priorSessions)

            let previousHeaviestWeight = previousSets.compactMap(\.weight).max() ?? 0
            if let bestWeightSet = currentSets.max(by: { ($0.weight ?? 0) < ($1.weight ?? 0) }),
               let weight = bestWeightSet.weight,
               weight > previousHeaviestWeight {
                achievements.append(
                    PersonalRecordAchievement(
                        exerciseName: exercise.exerciseName,
                        kind: .oneRepMax,
                        weightInPounds: weight,
                        reps: bestWeightSet.reps ?? 0
                    )
                )
            }

            let previousBestSetVolume = previousSets.compactMap { setVolume($0) }.max() ?? 0
            if let bestVolumeSet = currentSets.max(by: { setVolume($0) < setVolume($1) }),
               setVolume(bestVolumeSet) > previousBestSetVolume,
               let weight = bestVolumeSet.weight {
                achievements.append(
                    PersonalRecordAchievement(
                        exerciseName: exercise.exerciseName,
                        kind: .setVolume,
                        weightInPounds: weight,
                        reps: bestVolumeSet.reps ?? 0
                    )
                )
            }
        }

        return achievements
    }

    func completedWeightedVolume(in session: WorkoutSession) -> Double {
        session.exercises
            .filter { $0.loggingMode.showsWeight }
            .flatMap(\.sets)
            .filter(\.isCompleted)
            .reduce(0) { total, set in
                total + (set.weight ?? 0) * Double(set.reps ?? 0)
            }
    }

    private func sets(for exerciseName: String, in sessions: [WorkoutSession]) -> [WorkoutSet] {
        sessions
            .flatMap(\.exercises)
            .filter { sameExercise($0.exerciseName, exerciseName) && $0.loggingMode.showsWeight }
            .flatMap(\.sets)
            .filter { $0.isCompleted && ($0.weight ?? 0) > 0 && ($0.reps ?? 0) > 0 }
    }

    private func setVolume(_ set: WorkoutSet) -> Double {
        (set.weight ?? 0) * Double(set.reps ?? 0)
    }

    private func sameExercise(_ lhs: String, _ rhs: String) -> Bool {
        lhs.caseInsensitiveCompare(rhs) == .orderedSame
    }
}
