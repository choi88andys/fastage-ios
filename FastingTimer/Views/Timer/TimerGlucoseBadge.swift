//
//  TimerGlucoseBadge.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Capsule badge showing the latest glucose reading with trend arrow and stage verification.
struct TimerGlucoseBadge: View {
    let reading: GlucoseReading
    let isFasting: Bool
    let currentStage: FastingStage
    let glucoseTrend: GlucoseTrend
    let minutesSinceLastReading: Int?

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.sm) {
            Image(systemName: DesignSystem.Icon.glucose)
                .foregroundStyle(DesignSystem.Colors.glucose)

            Text(String(format: "%.0f", reading.value))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            Text(Strings.glucoseUnit)
                .font(DesignSystem.Typography.small)
                .foregroundStyle(DesignSystem.Colors.textSecondary)

            trendArrow
            recencyIndicator
            stageVerification
        }
        .padding(.horizontal, DesignSystem.Spacing.md)
        .padding(.vertical, DesignSystem.Spacing.sm)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(Capsule())
    }

    // MARK: - Subviews

    @ViewBuilder
    private var trendArrow: some View {
        if reading.isContinuous, glucoseTrend != .unknown {
            Image(systemName: glucoseTrend.sfSymbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(glucoseTrend.color)
        }
    }

    @ViewBuilder
    private var recencyIndicator: some View {
        if reading.isContinuous {
            if let mins = minutesSinceLastReading, mins >= 0, mins < 60 {
                Text("\(mins)m")
                    .font(DesignSystem.Typography.small)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
            }
        } else {
            Image(systemName: "diamond.fill")
                .font(.system(size: 6))
                .foregroundStyle(DesignSystem.Colors.textTertiary)
        }
    }

    @ViewBuilder
    private var stageVerification: some View {
        if isFasting {
            let verification = GlucoseAnalyticsEngine.verifyStage(
                stage: currentStage, currentGlucose: reading.value
            )
            Image(systemName: verification.isVerified ? DesignSystem.Icon.verified : DesignSystem.Icon.unverified)
                .font(.system(size: 14))
                .foregroundStyle(verification.isVerified ? DesignSystem.Colors.fastingActive : DesignSystem.Colors.warning)
        }
    }
}
