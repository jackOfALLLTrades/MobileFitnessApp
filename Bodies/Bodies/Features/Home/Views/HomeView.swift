//
//  HomeView.swift
//  Bodies
//
//  Created by Kaden Brooks on 10/22/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    let navigationResetID: UUID

    @AppStorage(AppPreferences.userNameKey) private var userName = ""
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin

    init(navigationResetID: UUID = UUID()) {
        self.navigationResetID = navigationResetID
    }

    var body: some View {
        NavigationStack {
            List {
                HomeDashboardSections()
            }
            .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
            .themeBackground()
            .navigationTitle(userName.isEmpty ? "Home" : "Hello, \(userName)")
        }
        .id(navigationResetID)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ], inMemory: true)
}
