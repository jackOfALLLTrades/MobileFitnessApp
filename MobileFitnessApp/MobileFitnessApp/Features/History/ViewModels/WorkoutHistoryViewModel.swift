//
//  WorkoutHistoryViewModel.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Observation
import SwiftData

/// Coordinates confirmed deletion for both the Profile preview and full history.
@MainActor
@Observable
final class WorkoutHistoryViewModel {
    var workoutToDelete: WorkoutSession?
    var showingDeleteConfirmation = false
    var showingDeleteError = false

    func requestDeletion(of session: WorkoutSession) {
        workoutToDelete = session
        showingDeleteConfirmation = true
    }

    func deleteWorkout(in modelContext: ModelContext) {
        guard let session = workoutToDelete else { return }
        defer { workoutToDelete = nil }
        do {
            try WorkoutSessionService(modelContext: modelContext).deleteSession(session)
        } catch {
            modelContext.rollback()
            showingDeleteError = true
        }
    }
}
