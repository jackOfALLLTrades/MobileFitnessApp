//
//  AppRootView.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 10/22/26.
//

import SwiftUI
import SwiftData

struct AppRootView: View {

    // MARK: - Dependencies

    @EnvironmentObject private var workoutSessionManager: WorkoutSessionManager
    @Environment(\.modelContext) private var modelContext

    // MARK: - Presentation State

    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    @State private var selectedTab = 0
    @State private var homeNavigationID = UUID()
    @State private var historyNavigationID = UUID()
    @State private var showingCancelConfirmation = false

    // MARK: - Content

    var body: some View {
        TabView(selection: $selectedTab) {

            withWorkoutBanner(DashboardView(navigationResetID: homeNavigationID))
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)

            withWorkoutBanner(RoutineListView())
                .tabItem {
                    Label("Workout", systemImage: "dumbbell")
                }
                .tag(1)
            withWorkoutBanner(HistoryView(navigationResetID: historyNavigationID))
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
                .tag(2)

        }
        .onChange(of: selectedTab) { previousTab, newTab in
            if previousTab == 0 && newTab != 0 {
                homeNavigationID = UUID()
            }
            if previousTab == 2 && newTab != 2 {
                historyNavigationID = UUID()
            }
        }
        .fullScreenCover(isPresented: activeWorkoutPresentation) {
            if let session = workoutSessionManager.summarySession {
                NavigationStack {
                    WorkoutSummaryView(session: session) {
                        workoutSessionManager.dismissSummary()
                    }
                }
                .tint(theme.accent)
                .preferredColorScheme(theme.colorScheme)
            } else if let session = workoutSessionManager.activeSession {
                NavigationStack {
                    ActiveWorkoutView(session: session)
                }
                .tint(theme.accent)
                .preferredColorScheme(theme.colorScheme)
            }
        }
        .confirmationDialog(
            "Cancel Workout?",
            isPresented: $showingCancelConfirmation,
            titleVisibility: .visible
        ) {
            Button("Cancel Workout", role: .destructive) {
                cancelWorkout()
            }

            Button("Keep Workout", role: .cancel) {}
        } message: {
            Text(
                "This will permanently discard your current workout. " +
                "Your logged sets will not be saved to workout history."
            )
        }
        .task {
            restoreActiveSession()
        }
    }

    // MARK: - Tab Banner Layout

    private func withWorkoutBanner<Content: View>(
        _ content: Content
    ) -> some View {
        let showsBanner = workoutSessionManager.activeSession != nil
            && workoutSessionManager.isMinimized
        return content
            .environment(\.tabBottomScrollMargin, showsBanner ? 88 : 16)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let session = workoutSessionManager.activeSession,
                   showsBanner {
                    MinimizedWorkoutBanner(
                        session: session,
                        onReopen: {
                            selectedTab = 1
                            workoutSessionManager.reopenSession()
                        },
                        onDiscard: { showingCancelConfirmation = true }
                    )
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 6)
                }
            }
    }

    // MARK: - Workout Presentation

    private var activeWorkoutPresentation: Binding<Bool> {
        Binding(
            get: {
                workoutSessionManager.summarySession != nil
                    || (workoutSessionManager.activeSession != nil
                        && !workoutSessionManager.isMinimized)
            },
            set: { isPresented in
                if !isPresented {
                    if workoutSessionManager.summarySession != nil {
                        workoutSessionManager.dismissSummary()
                    } else {
                        workoutSessionManager.minimizeSession()
                    }
                }
            }
        )
    }

    // MARK: - Session Management

    private func restoreActiveSession() {
        do {
            try workoutSessionManager.restoreActiveSession(
                from: modelContext
            )
        } catch {
            print("Failed to restore active workout: \(error)")
        }
    }

    private func cancelWorkout() {
        guard let session = workoutSessionManager.activeSession else {
            return
        }

        do {
            try workoutSessionManager.discardWorkout(session, in: modelContext)
        } catch {
            print("Failed to cancel workout: \(error)")
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(WorkoutSessionManager())
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ])
}
