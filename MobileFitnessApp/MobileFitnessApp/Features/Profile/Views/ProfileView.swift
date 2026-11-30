//
//  ProfileView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    
    
    //viewdata for profile
    @AppStorage(AppPreferences.userNameKey) private var userName = ""
    @AppStorage(AppPreferences.userAgeKey) private var userAge = 0
    @AppStorage(AppPreferences.userHeightInchesKey) private var userHeightInches = 0.0
    @AppStorage(AppPreferences.userWeightPoundsKey) private var userWeightPounds = 0.0
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    private var heightText: String {
        let total = Int(userHeightInches.rounded())
        return "\(total / 12)′ \(total % 12)″"
    }

    private var weightText: String {
        let value = weightUnit.displayedWeight(fromPounds: userWeightPounds)
        return "\(Int(value.rounded())) \(weightUnit.rawValue)"
    }
    
    
    
    @Environment(\.calendar) private var calendar
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin
    @AppStorage(AppPreferences.historyPreviewCountKey)
    private var savedPreviewCount = AppPreferences.defaultHistoryPreviewCount

    @Query private var recentSessions: [WorkoutSession]
    @State private var history = WorkoutHistoryViewModel()

    init() {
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
                Section("My Stats") {
                    LabeledContent("Name", value: userName)
                    LabeledContent("Age", value: "\(userAge)")
                    LabeledContent("Height", value: heightText)
                    LabeledContent("Weight", value: weightText)
                }
                .themeListRow()
                Section("Annual Calendar") {
                    AnnualWorkoutCalendarView(calendar: calendar)
                        .themeListRow()
                }
                Section("Progress") {
                    NavigationLink {
                        ExerciseProgressScreen()
                    } label: {
                        Label("Exercise Progress", systemImage: "chart.xyaxis.line")
                    }
                    .themeListRow()
                }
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
            .navigationTitle("Profile")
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
    }
}
