//
//  ActiveWorkoutNavigation.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI

/// Preserves native controls at the top and overlays a banner without resizing the list.
struct ActiveWorkoutNavigation: ViewModifier {
    let session: WorkoutSession
    let showsScrolledBanner: Bool
    let isReordering: Bool
    let onMinimize: () -> Void
    let onFinish: () -> Void

    func body(content: Content) -> some View {
        content
            .navigationTitle(showsScrolledBanner || isReordering ? "" : session.name)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar(.visible, for: .navigationBar)
            .toolbar {
                if !showsScrolledBanner && !isReordering {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: onMinimize) {
                            Image(systemName: "chevron.down")
                                .font(.headline)
                        }
                        .accessibilityLabel("Minimize workout")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Finish", action: onFinish)
                            .fontWeight(.semibold)
                    }
                }
            }
            .toolbarBackground(showsScrolledBanner || isReordering ? .hidden : .automatic, for: .navigationBar)
            .overlay(alignment: .top) {
                ActiveWorkoutBanner(
                    session: session,
                    onMinimize: onMinimize,
                    onFinish: onFinish
                )
                .padding(.horizontal, 12)
                .offset(y: -44)
                .opacity(showsScrolledBanner && !isReordering ? 1 : 0)
                .allowsHitTesting(showsScrolledBanner && !isReordering)
                .accessibilityHidden(!showsScrolledBanner || isReordering)
            }
    }
}
