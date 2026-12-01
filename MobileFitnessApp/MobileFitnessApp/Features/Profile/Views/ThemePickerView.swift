//
//  ThemePickerView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/9/26.
//

import SwiftUI

private enum ThemeChoice: Hashable {
    case preset(BodiesTheme)
    case custom(UUID)
}

private struct ThemeEditorPresentation: Identifiable {
    let id = UUID()
    let theme: CustomTheme?
}

struct ThemePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var theme: BodiesTheme
    @State private var store = CustomThemeStore.shared
    @State private var selection: ThemeChoice
    @State private var editor: ThemeEditorPresentation?
    @State private var themeToDelete: CustomTheme?
    @State private var showingDeleteConfirmation = false

    init(theme: Binding<BodiesTheme>) {
        _theme = theme
        let activeID = CustomThemeStore.shared.selectedThemeID
        if theme.wrappedValue == .custom, let activeID,
           CustomThemeStore.shared.themes.contains(where: { $0.id == activeID }) {
            _selection = State(initialValue: .custom(activeID))
        } else {
            _selection = State(initialValue: .preset(theme.wrappedValue == .custom ? .light : theme.wrappedValue))
        }
    }

    private let columns = [GridItem(.adaptive(minimum: 155), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    sectionHeader("Presets", subtitle: "Choose a starting look for Bodies.")
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(BodiesTheme.presets, id: \.self) { option in
                            Button { selection = .preset(option) } label: {
                                preview(name: option.displayName, background: option.background,
                                        surface: option.surface, accent: option.accent,
                                        colorScheme: option.colorScheme,
                                        selected: selection == .preset(option))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack(alignment: .center) {
                        sectionHeader("Your Themes", subtitle: "Create palettes for your own style.")
                        Spacer()
                        if !store.themes.isEmpty {
                            Button {
                                editor = ThemeEditorPresentation(theme: nil)
                            } label: {
                                Label("New", systemImage: "plus")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(theme.accent)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(.quaternary.opacity(0.5))
                            )
                        }
                    }

                    if store.themes.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "paintpalette")
                                .font(.title2)
                                .foregroundStyle(theme.accent)
                            Text("No Custom Themes")
                                .font(.headline)
                            Text("Create a palette with your background, card, and accent colors.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Button {
                                editor = ThemeEditorPresentation(theme: nil)
                            } label: {
                                Label("Create Theme", systemImage: "plus")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(theme.accent)
                            .background(theme.background, in: RoundedRectangle(cornerRadius: 10))
                            .overlay {
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(theme.accent.opacity(0.35), lineWidth: 1)
                            }
                            .padding(.top, 2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .background(theme.surface, in: RoundedRectangle(cornerRadius: 16))
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(store.themes) { custom in
                                VStack(spacing: 8) {
                                    Button { selection = .custom(custom.id) } label: {
                                        preview(name: custom.name, background: custom.background,
                                                surface: custom.surface, accent: custom.accent,
                                                colorScheme: custom.colorScheme,
                                                selected: selection == .custom(custom.id))
                                    }
                                    .buttonStyle(.plain)

                                    HStack(spacing: 10) {
                                        Button {
                                            editor = ThemeEditorPresentation(theme: custom)
                                        } label: {
                                            Image(systemName: "pencil")
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 42)
                                                .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .foregroundStyle(theme.accent)
                                        .background(theme.background, in: RoundedRectangle(cornerRadius: 10))
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 10)
                                                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                                        }
                                        .accessibilityLabel("Edit \(custom.name)")

                                        Button(role: .destructive) {
                                            themeToDelete = custom
                                            showingDeleteConfirmation = true
                                        } label: {
                                            Image(systemName: "trash")
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 42)
                                                .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .foregroundStyle(.red)
                                        .background(theme.background, in: RoundedRectangle(cornerRadius: 10))
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 10)
                                                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                                        }
                                        .accessibilityLabel("Delete \(custom.name)")
                                    }
                                    .font(.body.weight(.semibold))
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .themeBackground()
            .navigationTitle("Choose a Theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply", action: applySelection)
                        .fontWeight(.semibold)
                }
            }
            .confirmationDialog(
                "Delete this theme?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible,
                presenting: themeToDelete
            ) { custom in
                Button("Delete \(custom.name)", role: .destructive) {
                    let deletingActiveTheme = theme == .custom && store.selectedThemeID == custom.id
                    store.delete(custom.id)

                    if deletingActiveTheme {
                        let fallback = store.lastPresetTheme
                        selection = .preset(fallback)
                        theme = fallback
                    } else if selection == .custom(custom.id) {
                        if theme == .custom, let activeID = store.selectedThemeID {
                            selection = .custom(activeID)
                        } else {
                            selection = .preset(theme == .custom ? store.lastPresetTheme : theme)
                        }
                    }
                }
            } message: { custom in
                Text("\(custom.name) will be removed from this device.")
            }
            .sheet(item: $editor) { presentation in
                CustomThemeEditorView(theme: presentation.theme) { saved in
                    store.save(saved)
                    selection = .custom(saved.id)
                }
            }
        }
    }

    private func sectionHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title3.weight(.bold))
            Text(subtitle).font(.footnote).foregroundStyle(.secondary)
        }
    }

    private func preview(
        name: String,
        background: Color,
        surface: Color,
        accent: Color,
        colorScheme: ColorScheme,
        selected: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 6) {
                Text(name).font(.headline).lineLimit(1)
                Spacer(minLength: 2)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 7) {
                Text("Workout").font(.subheadline.weight(.semibold))
                HStack {
                    Label("Start Routine", systemImage: "play.fill")
                        .font(.caption.weight(.semibold))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(accent)
            }
            .padding(11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(surface, in: RoundedRectangle(cornerRadius: 10))
            HStack(spacing: 7) {
                ForEach(0..<3, id: \.self) { index in
                    let swatches = [background, surface, accent]
                    Circle().fill(swatches[index])
                        .overlay(Circle().strokeBorder(.primary.opacity(0.18), lineWidth: 1))
                        .frame(width: 17, height: 17)
                }
            }
            .accessibilityHidden(true)
        }
        .padding(13)
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background, in: RoundedRectangle(cornerRadius: 15))
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .strokeBorder(selected ? accent : Color.primary.opacity(0.16),
                              lineWidth: selected ? 2 : 1)
        }
        .environment(\.colorScheme, colorScheme)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func applySelection() {
        switch selection {
        case .preset(let preset):
            store.recordPresetSelection(preset)
            theme = preset
        case .custom(let id):
            store.select(id)
            theme = .custom
        }
        dismiss()
    }
}
