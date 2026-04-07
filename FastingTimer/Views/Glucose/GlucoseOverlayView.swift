//
//  GlucoseOverlayView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Compact badge showing current glucose value + trend arrow on the timer screen.
struct GlucoseOverlayView: View {
    let reading: GlucoseReading?
    let stageVerification: StageVerification?

    var body: some View {
        if let reading {
            HStack(spacing: DesignSystem.Spacing.sm) {
                glucoseBadge(reading: reading)
                if let verification = stageVerification {
                    verificationBadge(verification: verification)
                }
            }
            .transition(.opacity.combined(with: .scale))
        } else {
            Text(Strings.noGlucoseData)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textTertiary)
        }
    }

    private func glucoseBadge(reading: GlucoseReading) -> some View {
        HStack(spacing: DesignSystem.Spacing.xs) {
            Image(systemName: DesignSystem.Icon.glucose)
                .foregroundStyle(colorForRange(reading.range))

            Text("\(Int(reading.value))")
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(colorForRange(reading.range))

            Text(Strings.glucoseUnit)
                .font(DesignSystem.Typography.small)
                .foregroundStyle(DesignSystem.Colors.textTertiary)

            // Only show trend arrow when trend data is available (Dexcom API)
            // Manual entries have .unknown trend — no arrow shown
            if reading.trend != .unknown {
                Image(systemName: reading.trend.sfSymbol)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(trendColor(reading.trend))
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.md)
        .padding(.vertical, DesignSystem.Spacing.sm)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(Capsule())
    }

    private func verificationBadge(verification: StageVerification) -> some View {
        Image(systemName: verification.isVerified ? DesignSystem.Icon.verified : DesignSystem.Icon.unverified)
            .font(.system(size: 16))
            .foregroundStyle(verification.isVerified ? DesignSystem.Colors.fastingActive : DesignSystem.Colors.warning)
    }

    private func colorForRange(_ range: GlucoseRange) -> Color {
        switch range {
        case .low:      return DesignSystem.Colors.glucoseLow
        case .normal:   return DesignSystem.Colors.glucoseNormal
        case .elevated: return DesignSystem.Colors.glucoseElevated
        case .high:     return DesignSystem.Colors.glucoseHigh
        }
    }

    private func trendColor(_ trend: GlucoseTrend) -> Color {
        if trend.isRising { return DesignSystem.Colors.warning }
        if trend.isFalling { return DesignSystem.Colors.interactive }
        return DesignSystem.Colors.textSecondary
    }
}
