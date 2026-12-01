//
//  WorkoutHistoryRows.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI

/// Shared history links and swipe actions; the enclosing screen owns deletion confirmation.
struct WorkoutHistoryRows: View {
    let sessions: [WorkoutSession]
    let onDelete: (WorkoutSession) -> Void

    var body: some View {
        if sessions.isEmpty {
            ContentUnavailableView(
                "No Workouts Yet",
                systemImage: "clock.arrow.circlepath",
                description: Text("Finished workouts will show up here.")
            )
            .themeListRow()
        } else {
            ForEach(sessions) { session in
                NavigationLink {
                    WorkoutDetailView(session: session)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.name)
                            .font(.headline)
                        Text(session.startDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("\(session.exercises.count) exercises")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .themeListRow()
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    // The destructive role belongs to confirmation so the row stays visible.
                    Button { onDelete(session) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .tint(.red)
                }
            }
        }
    }
}
