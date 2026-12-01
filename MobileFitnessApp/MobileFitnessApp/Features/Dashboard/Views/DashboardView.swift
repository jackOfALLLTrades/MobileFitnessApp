//
//  DashboardView.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 10/22/26.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @AppStorage(AppPreferences.userNameKey) private var userName = ""

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack {
            WorkoutCalendarView()
                .navigationTitle(userName.isEmpty ? "Home" : "\(greeting), \(userName)!")
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ], inMemory: true)
}
