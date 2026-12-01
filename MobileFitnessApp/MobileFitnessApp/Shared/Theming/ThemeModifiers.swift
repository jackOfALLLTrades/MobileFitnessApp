//
//  ThemeModifiers.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI

private struct ThemeBackground: ViewModifier {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(theme.usesCustomSurfaces ? .hidden : .automatic)
            // Rebuild the list or form so its existing rows cannot retain the old palette.
            .id(theme)
            .background {
                if theme.usesCustomSurfaces {
                    theme.background.ignoresSafeArea()
                }
            }
    }
}

private struct ThemeListRow: ViewModifier {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    func body(content: Content) -> some View {
        content.listRowBackground(theme.usesCustomSurfaces ? theme.surface : nil)
    }
}

private struct ThemedBackButton: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Back", systemImage: "chevron.backward")
                            .labelStyle(.iconOnly)
                            .foregroundStyle(theme.accent)
                    }
                    .tint(theme.accent)
                }
            }
    }
}

extension View {
    func themedBackButton() -> some View {
        modifier(ThemedBackButton())
    }

    func themeBackground() -> some View {
        modifier(ThemeBackground())
    }

    func themeListRow() -> some View {
        modifier(ThemeListRow())
    }
}
