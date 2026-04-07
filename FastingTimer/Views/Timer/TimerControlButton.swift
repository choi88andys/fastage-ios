//
//  TimerControlButton.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct TimerControlButton: View {
    let title: String
    let isDestructive: Bool
    let action: () -> Void

    init(
        title: String,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isDestructive = isDestructive
        self.action = action
    }

    private var backgroundColor: Color {
        isDestructive
            ? DesignSystem.Component.StopButton.background
            : DesignSystem.Component.StartButton.background
    }

    private var foregroundColor: Color {
        isDestructive
            ? DesignSystem.Component.StopButton.foreground
            : DesignSystem.Component.StartButton.foreground
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DesignSystem.Component.StartButton.font)
                .foregroundStyle(foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: DesignSystem.Component.StartButton.height)
                .background(backgroundColor)
                .clipShape(Capsule())
        }
        .accessibilityLabel(title)
        .accessibilityIdentifier(isDestructive ? "stopFastingButton" : "startFastingButton")
    }
}
