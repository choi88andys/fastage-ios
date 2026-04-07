//
//  CircularProgressView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct CircularProgressView: View {
    let progress: Double
    let isActive: Bool
    let isCompleted: Bool

    private var progressColor: Color {
        if isCompleted {
            return DesignSystem.Component.TimerCircle.completedColor
        }
        return isActive
            ? DesignSystem.Component.TimerCircle.activeColor
            : DesignSystem.Component.TimerCircle.eatingColor
    }

    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(
                    DesignSystem.Component.TimerCircle.trackColor,
                    style: StrokeStyle(
                        lineWidth: DesignSystem.Component.TimerCircle.lineWidth,
                        lineCap: .round
                    )
                )

            // Progress
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    progressColor,
                    style: StrokeStyle(
                        lineWidth: DesignSystem.Component.TimerCircle.lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: Values.animationDuration), value: progress)
        }
        .frame(
            width: DesignSystem.Component.TimerCircle.size,
            height: DesignSystem.Component.TimerCircle.size
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            isCompleted
                ? Strings.goalReached
                : "\(Int(progress * 100))%"
        )
        .accessibilityValue(isActive ? Strings.fastingInProgress : Strings.eatingWindow)
    }
}
