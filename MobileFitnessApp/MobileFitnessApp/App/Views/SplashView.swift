//
//  SplashView.swift
//  MobileFitnessApp
//
//  Created by Ryan Domathoti on 11/9/26.
//

import SwiftUI

struct SplashView: View {

    var onFinish: () -> Void

    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @State private var rightWeightsSlidOff = false
    @State private var leftWeightsSlidOff = false
    @State private var barTilt = 0.0
    @State private var barFalling = false

    var body: some View {
        ZStack {
            theme.background
                .opacity(barFalling ? 0 : 1)
                .ignoresSafeArea()

            barbell
                .rotationEffect(.degrees(barTilt))
                .offset(y: barFalling ? 900 : 0)
        }
        .task {
            rightWeightsSlidOff = false
            leftWeightsSlidOff = false
            barTilt = 0
            barFalling = false

            do {
                try await Task.sleep(for: .seconds(0.25))
                withAnimation(.spring(response: 0.48, dampingFraction: 0.55)) {
                    barTilt = 35
                }

                try await Task.sleep(for: .seconds(0.32))
                withAnimation(.spring(response: 0.52, dampingFraction: 0.62)) {
                    rightWeightsSlidOff = true
                }

                try await Task.sleep(for: .seconds(0.55))
                withAnimation(.spring(response: 0.5, dampingFraction: 0.53)) {
                    barTilt = -35
                }

                try await Task.sleep(for: .seconds(0.3))
                withAnimation(.spring(response: 0.52, dampingFraction: 0.62)) {
                    leftWeightsSlidOff = true
                }

                try await Task.sleep(for: .seconds(0.58))
                withAnimation(.spring(response: 0.62, dampingFraction: 0.72)) {
                    barTilt = 0
                }

                try await Task.sleep(for: .seconds(0.58))
                withAnimation(.easeIn(duration: 0.48)) {
                    barFalling = true
                }

                try await Task.sleep(for: .seconds(0.48))
                onFinish()
            } catch is CancellationError {
                return
            } catch {
                return
            }
        }
    }

    // MARK: - Barbell

    private var barbell: some View {
        ZStack {
            Capsule()
                .fill(theme.accent.opacity(0.8))
                .frame(width: 240, height: 8)

            ForEach([-1.0, 1.0], id: \.self) { side in
                plate(width: 14, height: 76, x: 70, side: side)
                plate(width: 12, height: 52, x: 90, side: side)
            }
        }
    }

    private func plate(
        width: CGFloat,
        height: CGFloat,
        x: CGFloat,
        side: CGFloat
    ) -> some View {
        let hasSlidOff = side > 0 ? rightWeightsSlidOff : leftWeightsSlidOff

        return RoundedRectangle(cornerRadius: 3)
            .fill(theme.accent)
            .frame(width: width, height: height)
            .offset(x: side * (x + (hasSlidOff ? 190 : 0)), y: hasSlidOff ? 12 : 0)
            .opacity(hasSlidOff ? 0 : 1)
    }
}

#Preview {
    SplashView {}
}
