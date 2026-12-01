//
//  DeveloperHistorySection.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/9/26.
//

#if DEBUG
import SwiftUI
import SwiftData

struct DeveloperHistorySection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.calendar) private var calendar
    @AppStorage(AppPreferences.showOnboardingDemoKey)
    private var showOnboardingDemo = false
    @State private var confirmingClear = false
    @State private var result: String?

    var body: some View {
        Section("Developer Tools") {
            Button("Show Onboarding Screen") {
                showOnboardingDemo = true
            }
            .themeListRow()

            Button("Populate Demo History") {
                run {
                    let count = try history.populate(calendar: calendar)
                    return count == 0
                        ? "No new demo workouts were added for this date range."
                        : "Populated \(count) completed demo workouts."
                }
            }
            .themeListRow()

            Button("Add Demo Routines") {
                run {
                    let count = try history.populateRoutines()
                    return count == 0
                        ? "All demo routines are already in your routine list."
                        : "Added \(count) demo routines."
                }
            }
            .themeListRow()

            Button("Clear Workout History", role: .destructive) {
                confirmingClear = true
            }
            .themeListRow()
        }
        .confirmationDialog(
            "Clear Workout History?",
            isPresented: $confirmingClear,
            titleVisibility: .visible
        ) {
            Button("Clear All Completed Workouts", role: .destructive) {
                run {
                    let count = try history.clear()
                    return "Removed \(count) completed workouts."
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes all completed workouts, including real and demo sets and notes. Routines and any active workout are kept.")
        }
        .alert("Developer Tools", isPresented: Binding(
            get: { result != nil },
            set: { if !$0 { result = nil } }
        )) {
            Button("OK") { result = nil }
        } message: {
            Text(result ?? "")
        }
    }

    private var history: DeveloperWorkoutHistory {
        DeveloperWorkoutHistory(modelContext: modelContext)
    }

    private func run(_ action: () throws -> String) {
        do {
            result = try action()
        } catch {
            result = "Couldn’t update workout history. \(error.localizedDescription)"
        }
    }
}
#endif
