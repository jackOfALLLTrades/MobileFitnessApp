//
//  DashboardView.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 10/22/26.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    let navigationResetID: UUID

    @AppStorage(AppPreferences.userNameKey) private var userName = ""
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin

    init(navigationResetID: UUID = UUID()) {
        self.navigationResetID = navigationResetID
    }

    var body: some View {
        NavigationStack {
            List {
                ProgressDashboardSections()
            }
            .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
            .themeBackground()
            .navigationTitle(userName.isEmpty ? "Home" : "Hello, \(userName)")
        }
        .id(navigationResetID)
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
