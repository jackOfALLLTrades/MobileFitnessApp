//
//  CustomThemeEditorView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/30/26.
//

import SwiftUI

struct CustomThemeEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppPreferences.themeKey) private var appTheme: BodiesTheme = .light
    @State private var name: String
    @State private var background: Color
    @State private var surface: Color
    @State private var accent: Color
    @State private var errorMessage: String?

    private let existingTheme: CustomTheme?
    private let onSave: (CustomTheme) -> Void

    init(theme: CustomTheme?, onSave: @escaping (CustomTheme) -> Void) {
        existingTheme = theme
        self.onSave = onSave
        _name = State(initialValue: theme?.name ?? "")
        _background = State(initialValue: theme?.background ?? Color(red: 0.10, green: 0.10, blue: 0.13))
        _surface = State(initialValue: theme?.surface ?? Color(red: 0.18, green: 0.18, blue: 0.22))
        _accent = State(initialValue: theme?.accent ?? Color(red: 0.35, green: 0.75, blue: 0.48))
    }

    private var previewScheme: ColorScheme { background.relativeLuminance > 0.179 ? .light : .dark }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Theme name", text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                } header: {
                    Text("Name")
                } footer: {
                    Text("Give this palette a name you’ll recognize in your theme list.")
                }
                .themeListRow()

                Section {
                    ColorPicker("Background", selection: $background, supportsOpacity: false)
                    ColorPicker("Cards and sections", selection: $surface, supportsOpacity: false)
                    ColorPicker("Accent", selection: $accent, supportsOpacity: false)
                } header: {
                    Text("Colors")
                } footer: {
                    Text("Background colors appear behind pages. Card colors separate sections, and the accent highlights buttons and selections.")
                }
                .themeListRow()
                .tint(appTheme.accent)

                Section("Preview") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("HOME").font(.system(size: 24, weight: .black, design: .rounded))
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("This Week").font(.headline)
                                Text("4 workouts completed").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "figure.strengthtraining.traditional")
                                .foregroundStyle(accent)
                                .font(.title2)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(surface, in: RoundedRectangle(cornerRadius: 14))
                        Label("Add Set", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .foregroundStyle(accent)
                            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(.vertical, 6)
                    .listRowBackground(background)
                    .environment(\.colorScheme, previewScheme)
                }
                .themeListRow()
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .tint(appTheme.accent)
            .navigationTitle(existingTheme == nil ? "New Theme" : "Edit Theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .alert("Adjust Your Theme", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var canSave: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty
            && !CustomThemeStore.shared.containsTheme(named: trimmed, excludingID: existingTheme?.id)
            && CustomTheme.validationMessage(background: background, surface: surface, accent: accent) == nil
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Enter a name for this theme."
            return
        }
        guard !CustomThemeStore.shared.containsTheme(named: trimmed, excludingID: existingTheme?.id) else {
            errorMessage = "A theme with that name already exists. Choose a different name."
            return
        }
        if let warning = CustomTheme.validationMessage(background: background, surface: surface, accent: accent) {
            errorMessage = warning
            return
        }
        onSave(CustomTheme(
            id: existingTheme?.id ?? UUID(),
            name: trimmed,
            background: background,
            surface: surface,
            accent: accent
        ))
        dismiss()
    }
}
