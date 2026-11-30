//
//  WorkoutSessionService.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import Foundation
import SwiftData

/// Owns persistence for the beginning and end of a workout, independently of UI state.
@MainActor
struct WorkoutSessionService {
    let modelContext: ModelContext

    func createSession(from routine: Routine) throws -> WorkoutSession {
        let session = WorkoutSession(name: routine.name)

        modelContext.insert(session)

        let orderedExercises = routine.exercises.sorted {
            $0.order < $1.order
        }

        for (exerciseIndex, routineExercise) in orderedExercises.enumerated() {

            let workoutExercise = WorkoutExercise(
                exerciseName: routineExercise.exercise.name,
                order: exerciseIndex
            )

            workoutExercise.session = session
            modelContext.insert(workoutExercise)

            let plannedSetCount = max(1, routineExercise.plannedSets)

            for setIndex in 0..<plannedSetCount {

                let workoutSet = WorkoutSet(order: setIndex)
                workoutSet.workoutExercise = workoutExercise

                modelContext.insert(workoutSet)
            }
        }

        try modelContext.save()
        return session
    }

    /// Pass `bodyWeightKg` explicitly to override the weight saved in Settings.
    func finishSession(
        _ session: WorkoutSession,
        bodyWeightKg: Double? = nil
    ) throws {
        let endDate = Date()
        session.endDate = endDate
        session.isCompleted = true

        let weightKg = bodyWeightKg
            ?? UserDefaults.standard.double(forKey: "profile.weightKg")

        session.caloriesBurned = estimateCalories(
            for: session,
            bodyWeightKg: weightKg,
            endDate: endDate
        )

        try modelContext.save()
    }

    func discardSession(_ session: WorkoutSession) throws {
        modelContext.delete(session)
        try modelContext.save()
    }

    func latestUnfinishedSession() throws -> WorkoutSession? {
        var descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted == false },
            sortBy: [SortDescriptor(\WorkoutSession.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    // MARK: - Calorie Estimate

    private func estimateCalories(
        for session: WorkoutSession,
        bodyWeightKg: Double,
        endDate: Date
    ) -> Double? {
        let muscleGroups = muscleGroupsByExerciseName()

        let inputs = session.exercises.map { workoutExercise in
            CalorieEstimator.ExerciseInput(
                met: ExerciseMET.met(
                    forExerciseNamed: workoutExercise.exerciseName,
                    muscleGroup: muscleGroups[normalized(workoutExercise.exerciseName)]
                ),
                completedSets: workoutExercise.sets.filter(\.isCompleted).count
            )
        }

        return CalorieEstimator.estimateKcal(
            bodyWeightKg: bodyWeightKg,
            wallClockDuration: endDate.timeIntervalSince(session.startDate),
            exercises: inputs
        )
    }

    // WorkoutExercise only snapshots the name, so look up muscle groups from the library.
    private func muscleGroupsByExerciseName() -> [String: String] {
        let exercises = (try? modelContext.fetch(FetchDescriptor<Exercise>())) ?? []

        var result: [String: String] = [:]
        for exercise in exercises {
            if let group = exercise.muscleGroup {
                result[normalized(exercise.name)] = group
            }
        }
        return result
    }

    private func normalized(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
