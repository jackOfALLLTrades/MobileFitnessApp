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
                            if let url = info.imageURL {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(maxWidth: .infinity, maxHeight: 220)
                            } else {
                                Image(systemName: "figure.strengthtraining.traditional")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, minHeight: 120)
                            }
                        }

            if info.name.lowercased() != exerciseName.lowercased() {
                Section {
                    Text("Showing info for \(info.name)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if !info.primaryMuscles.isEmpty {
                Section("Target Muscles") {
                    Text(info.primaryMuscles.joined(separator: ", "))
                }
            }

            if !info.secondaryMuscles.isEmpty {
                Section("Also Works") {
                    Text(info.secondaryMuscles.joined(separator: ", "))
                }
            }

            if !info.equipment.isEmpty {
                Section("Equipment") {
                    Text(info.equipment.joined(separator: ", "))
                }
            }

            if !info.description.isEmpty {
                Section("How To") {
                    Text(info.description)
                }
            }

            Section {
                Text("Exercise info from wger.de (CC-BY-SA)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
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
