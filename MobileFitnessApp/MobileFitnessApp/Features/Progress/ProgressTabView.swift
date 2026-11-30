//
//  ProgressTabView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/29/26.
//

import SwiftUI

struct ProgressTabView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("This Week") {
                    ProgressStatsView()
                }
                Section("Exercise Progress") {
                    ExerciseProgressView()
                }
            }
            .themeBackground()
            .navigationTitle("Progress")
        }
    }
}
