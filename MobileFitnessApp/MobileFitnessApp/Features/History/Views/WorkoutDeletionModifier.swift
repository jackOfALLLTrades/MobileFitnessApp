//
//  WorkoutDeletionModifier.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData

private struct WorkoutDeletionModifier: ViewModifier {
    @Environment(\.modelContext) private var modelContext
    @Bindable var history: WorkoutHistoryViewModel

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                "Delete Workout?",
                isPresented: $history.showingDeleteConfirmation,
                titleVisibility: .visible,
                presenting: history.workoutToDelete
            ) { _ in
                Button("Delete Workout", role: .destructive) {
                    history.deleteWorkout(in: modelContext)
                }
                Button("Cancel", role: .cancel) { history.workoutToDelete = nil }
            } message: { session in
                Text("Delete the \(session.name) workout from \(session.startDate.formatted(date: .abbreviated, time: .shortened))? Its logged sets and notes will also be deleted.")
            }
            .alert("Couldn’t Delete Workout", isPresented: $history.showingDeleteError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please try again.")
            }
    }
}

extension View {
    func workoutDeletionDialogs(using history: WorkoutHistoryViewModel) -> some View {
        modifier(WorkoutDeletionModifier(history: history))
    }
}
