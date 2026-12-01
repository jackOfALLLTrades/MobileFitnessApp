//
//  ExerciseInfoView.swift
//  Bodies
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import SwiftUI

struct ExerciseInfoView: View {

    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    let exerciseName: String

    @State private var viewModel = ExerciseInfoViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .loading:
                    ProgressView("Loading…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .loaded(let info):
                    infoList(info)
                case .failed(let message):
                    ContentUnavailableView(
                        "Info Unavailable",
                        systemImage: "info.circle",
                        description: Text(message)
                    )
                }
            }
            .themeBackground()
            .navigationTitle(exerciseName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(theme.accent)
        .task(id: exerciseName) {
            await viewModel.load(for: exerciseName)
        }
    }

    private func infoList(_ info: ExerciseInfo) -> some View {
        List {
            Section {
                exerciseImage(info.imageURL)
            }
            .themeListRow()

            if !info.primaryMuscles.isEmpty {
                Section("Target Muscles") {
                    Text(info.primaryMuscles.joined(separator: ", "))
                }
                .themeListRow()
            }

            if !info.secondaryMuscles.isEmpty {
                Section("Also Works") {
                    Text(info.secondaryMuscles.joined(separator: ", "))
                }
                .themeListRow()
            }

            if !info.equipment.isEmpty {
                Section("Equipment") {
                    Text(info.equipment.joined(separator: ", "))
                }
                .themeListRow()
            }

            if !info.description.isEmpty {
                Section("How To") {
                    Text(info.description)
                }
                .themeListRow()
            }

            Section {
                Text("Exercise info from wger.de (CC-BY-SA)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .themeListRow()
        }
    }

    @ViewBuilder
    private func exerciseImage(_ url: URL?) -> some View {
        if let url {
            AsyncImage(url: url) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 220)
                } else if phase.error != nil {
                    noImageAvailable
                } else {
                    ProgressView()
                        .tint(theme.accent)
                        .frame(maxWidth: .infinity, minHeight: 150)
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            noImageAvailable
        }
    }

    private var noImageAvailable: some View {
        VStack(spacing: 8) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 42))
            Text("No Image Available")
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, minHeight: 150)
    }

}
