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
    @AppStorage(AppPreferences.hasOnboardedKey) private var hasOnboarded = false

    @StateObject private var workoutSessionManager =
        WorkoutSessionManager()

    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if hasOnboarded {
                    AppRootView()
                        .environmentObject(workoutSessionManager)
                } else {
                    OnboardingView()
                }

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
