//
//  ExerciseProgressCalculator.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/8/26.
//

import Foundation

enum ProgressMetric: Equatable {
    case weight
    case reps
    case seconds

    init(_ mode: ExerciseLoggingMode) {
        switch mode {
        case .weighted: self = .weight
        case .bodyweight: self = .reps
        case .timed: self = .seconds
        }
    }

    func unitLabel(weightUnit: WorkoutWeightUnit) -> String {
        switch self {
        case .weight: return weightUnit.rawValue
        case .reps: return "reps"
        case .seconds: return "sec"
        }
    }
}

struct ExerciseProgressPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

struct ExerciseProgressCalculator {

    func loggedExerciseNames(in sessions: [WorkoutSession]) -> [String] {
        let allNames = Set(
            sessions
                .filter(\.isCompleted)
                .flatMap { $0.exercises.map(\.exerciseName) }
        )

        return allNames
            .filter { !points(for: $0, in: sessions).isEmpty }
            .sorted()
    }

    func metric(for exerciseName: String, in sessions: [WorkoutSession]) -> ProgressMetric {
        let latest = sessions
            .sorted { $0.startDate > $1.startDate }
            .flatMap(\.exercises)
            .first { $0.exerciseName == exerciseName }

        return ProgressMetric(latest?.loggingMode ?? .weighted)
    }

    func points(for exerciseName: String, in sessions: [WorkoutSession]) -> [ExerciseProgressPoint] {
        let metric = metric(for: exerciseName, in: sessions)
        var result: [ExerciseProgressPoint] = []

        for session in sessions where session.isCompleted {
            let values = session.exercises
                .filter { $0.exerciseName == exerciseName }
                .flatMap { $0.sets }
                .filter { $0.isCompleted }
                .compactMap { value(of: $0, metric: metric) }

            if let best = values.max(), best > 0 {
                result.append(ExerciseProgressPoint(date: session.startDate, value: best))
            }
        }

        return result.sorted { $0.date < $1.date }
    }

    private func value(of workoutSet: WorkoutSet, metric: ProgressMetric) -> Double? {
        switch metric {
        case .weight: return workoutSet.weight
        case .reps, .seconds: return workoutSet.reps.map(Double.init)
        }
    }
}
