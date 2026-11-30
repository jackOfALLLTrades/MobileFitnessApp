//
//  WorkoutHistoryView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/6/26.
//

import SwiftUI
import SwiftData

struct WorkoutHistoryView: View {
    @Query(filter: #Predicate<WorkoutSession> { $0.isCompleted },
           sort: \WorkoutSession.startDate, order: .reverse)
    private var sessions: [WorkoutSession]

    @State private var history = WorkoutHistoryViewModel()

    var body: some View {
        List {
            Section("Progress") {
                ExerciseProgressView()
                    .themeListRow()
            }

            Section("Previous Workouts") {
                WorkoutHistoryRows(
                    sessions: sessions,
                    onDelete: history.requestDeletion
                )
            }
        }
        .themeBackground()
        .navigationTitle("History")
        .themedBackButton()
        .workoutDeletionDialogs(using: history)
    }
}
