//
//  HistoryDashboardView.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData

struct HistoryDashboardView: View {
    let navigationResetID: UUID

    @Environment(\.calendar) private var calendar
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin
    @AppStorage(AppPreferences.historyPreviewCountKey)
    private var savedPreviewCount = AppPreferences.defaultHistoryPreviewCount

    @Query private var recentSessions: [WorkoutSession]
    @State private var history = WorkoutHistoryViewModel()

    init(navigationResetID: UUID) {
        self.navigationResetID = navigationResetID

        var descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted },
            sortBy: [SortDescriptor(\WorkoutSession.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = AppPreferences.defaultHistoryPreviewCount + 1
        _recentSessions = Query(descriptor)
    }

    private var previewCount: Int {
        AppPreferences.historyPreviewCounts.contains(savedPreviewCount)
            ? savedPreviewCount : AppPreferences.defaultHistoryPreviewCount
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Annual Calendar") {
                    AnnualWorkoutCalendarView(calendar: calendar)
                        .themeListRow()
                }
                WorkoutCalendarSections()
                Section("History") {
                    WorkoutHistoryRows(
                        sessions: Array(recentSessions.prefix(previewCount)),
                        onDelete: history.requestDeletion
                    )
                    if recentSessions.count > previewCount {
                        NavigationLink("View All Workouts") { WorkoutHistoryView() }
                            .themeListRow()
                    }
                }
            }
            .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
            .themeBackground()
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { SettingsView() } label: {
                        Label("Settings", systemImage: "gearshape")
                            .labelStyle(.iconOnly)
                    }
                }
            }
            .workoutDeletionDialogs(using: history)
        }
        .id(navigationResetID)
    }
}
