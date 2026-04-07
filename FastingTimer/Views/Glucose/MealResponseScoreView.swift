//
//  MealResponseScoreView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Post-meal glucose response score card with gauge and breakdown.
struct MealResponseScoreView: View {
    let score: MealResponseScore

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            Label(Strings.mealScore, systemImage: DesignSystem.Icon.mealScore)
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            HStack(spacing: DesignSystem.Spacing.xxl) {
                // Score gauge
                ZStack {
                    Circle()
                        .stroke(DesignSystem.Colors.fastingTrack, lineWidth: 8)

                    Circle()
                        .trim(from: 0, to: Double(score.score) / 100)
                        .stroke(scoreColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 0) {
                        Text("\(score.score)")
                            .font(DesignSystem.Typography.statNumber)
                            .foregroundStyle(scoreColor)

                        Text("/100")
                            .font(DesignSystem.Typography.small)
                            .foregroundStyle(DesignSystem.Colors.textTertiary)
                    }
                }
                .frame(width: 100, height: 100)

                // Breakdown
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
                    breakdownRow(
                        label: Strings.glucoseUnit,
                        value: String(format: "%.0f → %.0f", score.baselineGlucose, score.peakGlucose)
                    )
                    breakdownRow(
                        label: "Spike",
                        value: String(format: "+%.0f mg/dL", score.spikeMagnitude)
                    )
                    breakdownRow(
                        label: "Recovery",
                        value: String(format: "%.0f min", score.recoveryMinutes)
                    )
                }
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    private func breakdownRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
            Spacer()
            Text(value)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
        }
    }

    private var scoreColor: Color {
        if score.score >= 75 { return DesignSystem.Colors.glucoseNormal }
        if score.score >= 50 { return DesignSystem.Colors.glucoseElevated }
        return DesignSystem.Colors.destructive
    }
}
