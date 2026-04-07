//
//  AchievementCardView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct AchievementCardView: View {
    let achievement: Achievement
    let isUnlocked: Bool
    let progress: Double

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 44

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? achievement.color.opacity(0.15) : DesignSystem.Colors.fastingTrack)
                    .frame(width: badgeSize, height: badgeSize)

                Image(systemName: achievement.icon)
                    .font(.system(size: badgeSize * 0.45))
                    .foregroundStyle(isUnlocked ? achievement.color : DesignSystem.Colors.textTertiary)
            }

            Text(achievement.title)
                .font(DesignSystem.Typography.small)
                .foregroundStyle(isUnlocked ? DesignSystem.Colors.textPrimary : DesignSystem.Colors.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            if !isUnlocked {
                ProgressView(value: progress)
                    .tint(achievement.color)
                    .frame(width: badgeSize)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(achievement.title), \(isUnlocked ? "unlocked" : "locked")")
    }
}
