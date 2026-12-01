//
//  WorkoutSessionManager.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import Foundation
import SwiftData
import Combine

/// Coordinates saved workout lifecycle operations with active and minimized app state.
@MainActor
final class WorkoutSessionManager: ObservableObject {

    @Published private(set) var activeSession: WorkoutSession?
    @Published private(set) var isMinimized = false
    @Published private(set) var summarySession: WorkoutSession?

    // Update app state only after the corresponding persistence operation succeeds.
    func startWorkout(from routine: Routine, in modelContext: ModelContext) throws {
        guard activeSession == nil, summarySession == nil else { return }
        let session = try WorkoutSessionService(modelContext: modelContext)
            .createSession(from: routine)
        activeSession = session
        isMinimized = false
    }

    func finishWorkout(
        _ session: WorkoutSession,
        in modelContext: ModelContext,
        updateRoutine: Bool = false,
        autoSaveRoutineSets: Bool = true
    ) throws {
        try WorkoutSessionService(modelContext: modelContext).finishSession(
                session,
                updateRoutine: updateRoutine,
                autoSaveRoutineSets: autoSaveRoutineSets
            )
        summarySession = session
        clearSession()
    }

    func dismissSummary() {
        summarySession = nil
    }

    func discardWorkout(_ session: WorkoutSession, in modelContext: ModelContext) throws {
        try WorkoutSessionService(modelContext: modelContext).deleteSession(session)
        clearSession()
    }

    func minimizeSession() {
        guard activeSession != nil else { return }
        isMinimized = true
    }

    func reopenSession() {
        guard activeSession != nil else { return }
        isMinimized = false
    }

    private func clearSession() {
        activeSession = nil
        isMinimized = false
    }

    func restoreActiveSession(
        from modelContext: ModelContext
    ) throws {
        guard activeSession == nil, summarySession == nil else { return }

        if let session = try WorkoutSessionService(modelContext: modelContext)
            .latestUnfinishedSession() {
            activeSession = session
            isMinimized = true
        }
    }
}
