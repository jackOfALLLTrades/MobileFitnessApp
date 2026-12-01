//
//  CustomThemeEditorView.swift
//  MobileFitnessApp
//
//  Created by Ryan Domathoti on 11/30/26.
//

import SwiftUI

struct CustomThemeEditorView: View {
    @Environment(\.dismiss) private var dismiss

    var onSave: () -> Void

    @State private var background: Color
    @State private var surface: Color
    @State private var accent: Color

    init(onSave: @escaping () -> Void) {
        let store = CustomThemeStore.shared
        _background = State(initialValue: store.background)
        _surface = State(initialValue: store.surface)
        _accent = State(initialValue: store.accent)
        self.onSave = onSave
    }

    private var errorMessage: String? {
        CustomThemeStore.validationMessage(
            background: background, surface: surface, accent: accent
        )
    }

    private var textColor: Color {
        background.relativeLuminance > 0.179 ? .black : .white
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Colors") {
                    ColorPicker("Background", selection: $background, supportsOpacity: false)
                    ColorPicker("Cards", selection: $surface, supportsOpacity: false)
                    ColorPicker("Accent", selection: $accent, supportsOpacity: false)
                }

                Section("Preview") {
                    preview
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Custom Theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        CustomThemeStore.shared.save(
                            background: background, surface: surface, accent: accent
                        )
                        onSave()
                        dismiss()
                    }
                    .disabled(errorMessage != nil)
                }
            }
        }
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Workout").font(.subheadline.weight(.semibold))
            Label("Start Routine", systemImage: "play.fill")
                .font(.caption)
                .foregroundStyle(accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(surface, in: RoundedRectangle(cornerRadius: 8))
        .padding(12)
        .foregroundStyle(textColor)
        .background(background, in: RoundedRectangle(cornerRadius: 12))
    }
}
