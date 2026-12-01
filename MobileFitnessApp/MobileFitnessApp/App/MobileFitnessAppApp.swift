//
//  MobileFitnessAppApp.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 10/22/26.
//

import SwiftUI
import SwiftData

@main
struct MobileFitnessAppApp: App {

    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @StateObject private var workoutSessionManager =
        WorkoutSessionManager()

    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                AppLaunchView(workoutSessionManager: workoutSessionManager)

                if showSplash {
                    SplashView {
                        showSplash = false
                    }
                }
            }
            .tint(theme.accent)
            .preferredColorScheme(theme.colorScheme)
        }
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ])
    }
}

private struct AppLaunchView: View {
    @AppStorage(AppPreferences.hasOnboardedKey) private var hasOnboarded = false
#if DEBUG
    @AppStorage(AppPreferences.showOnboardingDemoKey)
    private var showOnboardingDemo = false
#endif
    @AppStorage(AppPreferences.profileAgeKey) private var profileAge = 0
    @AppStorage(AppPreferences.profileHeightCentimetersKey)
    private var profileHeightCentimeters = 0.0
    @AppStorage(AppPreferences.profileWeightKilogramsKey)
    private var profileWeightKilograms = 0.0
    let workoutSessionManager: WorkoutSessionManager
    @Query private var routines: [Routine]
    @Query private var workouts: [WorkoutSession]

    private var hasExistingProfile: Bool {
        profileAge > 0 || profileHeightCentimeters > 0 || profileWeightKilograms > 0
    }

    private var shouldShowOnboarding: Bool {
#if DEBUG
        if showOnboardingDemo { return true }
#endif
        return !hasOnboarded && !hasExistingProfile && routines.isEmpty && workouts.isEmpty
    }

    var body: some View {
        if !shouldShowOnboarding {
            AppRootView()
                .environmentObject(workoutSessionManager)
                .onAppear { hasOnboarded = true }
        } else {
            OnboardingView()
        }
    }
}
