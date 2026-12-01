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
                Section("Exercise Progress") {
                    ExerciseProgressView()
                        .themeListRow()
                }
                Section("Muscles Worked This Week") {
                    MusclesThisWeekView()
                        .themeListRow()
                }
                Section("This Week") {
                    ProgressStatsView()
                        .themeListRow()
                }
            }
            .themeBackground()
            .navigationTitle("Progress")
        }
    }
}
