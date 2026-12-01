//
//  ProgressTabView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/29/26.
//

import SwiftUI
import SwiftData

struct ProgressDashboardSections: View {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @Query(
        filter: #Predicate<WorkoutSession> { $0.isCompleted },
        sort: \WorkoutSession.startDate,
        order: .reverse
    )
    private var completedWorkouts: [WorkoutSession]

    var body: some View {
        Group {
            if let lastWorkout = completedWorkouts.first {
                Section("Last Workout") {
                    NavigationLink {
                        WorkoutSummaryView(session: lastWorkout)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Label("View Last Workout", systemImage: "clock.arrow.circlepath")
                                .font(.headline)
                            Text("\(lastWorkout.name) · \(lastWorkout.startDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                    .tint(theme.accent)
                    .themeListRow()
                }
            }

            Section("This Week") {
                ProgressStatsView()
                    .themeListRow()
            }
            Section("Exercise Progress") {
                ExerciseProgressView()
                    .themeListRow()
            }
            Section("Muscles Worked This Week") {
                MusclesThisWeekView()
                    .themeListRow()
            }
        }
    }
}
