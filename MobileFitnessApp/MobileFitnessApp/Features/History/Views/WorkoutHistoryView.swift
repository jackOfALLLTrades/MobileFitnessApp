//
//  WorkoutHistoryView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/6/26.
//

import SwiftUI
import SwiftData

struct WorkoutHistoryView: View {
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin

    @Query(filter: #Predicate<WorkoutSession> { $0.isCompleted },
           sort: \WorkoutSession.startDate, order: .reverse)
    private var sessions: [WorkoutSession]

    @State private var history = WorkoutHistoryViewModel()

    var body: some View {
        List {
            WorkoutHistoryRows(sessions: sessions, onDelete: history.requestDeletion)
        }
        .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
        .themeBackground()
        .navigationTitle("History")
        .themedBackButton()
        .workoutDeletionDialogs(using: history)
    }
}
