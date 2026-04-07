//
//  FastingStageView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct FastingStageView: View {
    let elapsedTime: TimeInterval
    @ScaledMetric(relativeTo: .body) private var stageIconSize: CGFloat = 16
    @ScaledMetric(relativeTo: .caption) private var hintIconSize: CGFloat = 11

    private var elapsedHours: Double {
        elapsedTime / 3600.0
    }

    private var currentStage: FastingStage {
        FastingStage.stage(for: elapsedHours)
    }

    private var stageProgress: Double {
        currentStage.progress(elapsedHours: elapsedHours)
    }

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            // Stage indicator dots
            stageIndicator

            // Current stage info
            HStack(spacing: DesignSystem.Spacing.sm) {
                Image(systemName: currentStage.icon)
                    .font(.system(size: stageIconSize, weight: .semibold))
                    .foregroundStyle(currentStage.color)

                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                    Text(currentStage.title)
                        .font(DesignSystem.Typography.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(currentStage.color)

                    Text(currentStage.description)
                        .font(DesignSystem.Typography.small)
                        .foregroundStyle(DesignSystem.Colors.textSecondary)
                        .lineLimit(2)
                }

                Spacer()
            }
            .padding(.horizontal, DesignSystem.Spacing.lg)
            .padding(.vertical, DesignSystem.Spacing.md)
            .background(currentStage.color.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))

            // Next stage hint
            if let next = currentStage.nextStage {
                let hoursToNext = next.startHour - elapsedHours
                if hoursToNext > 0 {
                    HStack(spacing: DesignSystem.Spacing.xs) {
                        Image(systemName: next.icon)
                            .font(.system(size: hintIconSize))
                        Text("nextStageHint".localized(with: next.title))
                            .font(DesignSystem.Typography.small)
                        Text(formatHoursMinutes(hoursToNext))
                            .font(DesignSystem.Typography.small)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                }
            }
        }
    }

    // MARK: - Stage Indicator Dots

    private var stageIndicator: some View {
        HStack(spacing: DesignSystem.Spacing.xs) {
            ForEach(FastingStage.allCases, id: \.rawValue) { stage in
                let isActive = stage.rawValue <= currentStage.rawValue
                let isCurrent = stage == currentStage

                Circle()
                    .fill(isActive ? stage.color : DesignSystem.Colors.fastingTrack)
                    .frame(width: isCurrent ? 10 : 6, height: isCurrent ? 10 : 6)
                    .animation(.easeInOut(duration: Values.animationDuration), value: currentStage)
            }
        }
    }

    // MARK: - Helpers

    private func formatHoursMinutes(_ hours: Double) -> String {
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        if h > 0 {
            return "\(h)" + "hours".localized() + " \(m)" + "minutes".localized()
        }
        return "\(m)" + "minutes".localized()
    }
}
