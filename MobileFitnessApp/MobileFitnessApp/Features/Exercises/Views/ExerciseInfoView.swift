//
//  ExerciseInfoView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import SwiftUI

struct ExerciseInfoView: View {

    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    let exerciseName: String

    private enum LoadState {
        case loading
        case loaded(ExerciseInfo)
        case failed(String)
    }

    @State private var state: LoadState = .loading
    private let service = ExerciseInfoService()

    var body: some View {
        NavigationStack {
            Group {
                switch state {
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
        .task { await load() }
    }

    private func infoList(_ info: ExerciseInfo) -> some View {
        List {
            Section {
                exerciseImage(info.imageURL)
            }
            .themeListRow()

            if info.imageURL == nil,
               info.name.lowercased() != exerciseName.lowercased() {
                Section {
                    Text("Showing info for \(info.name)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .themeListRow()
            }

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

    private func load() async {
        do {
            state = .loaded(try await service.info(for: exerciseName))
        } catch ExerciseInfoError.notFound {
            state = .failed("There's no info for this exercise yet. Custom exercises may not be in the exercise database.")
        } catch {
            state = .failed("Couldn't load info. Check your internet connection and try again.")
        }
    }
}
