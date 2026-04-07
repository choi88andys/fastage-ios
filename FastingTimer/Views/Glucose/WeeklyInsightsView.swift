//
//  WeeklyInsightsView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Card-based weekly summary with fasting-glucose correlation and trends.
struct WeeklyInsightsView: View {
    let insight: WeeklyInsight?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            Label(Strings.weeklyInsights, systemImage: DesignSystem.Icon.insights)
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            if let insight {
                VStack(spacing: DesignSystem.Spacing.sm) {
                    insightRow(
                        icon: "timer",
                        title: Strings.averageDuration,
                        value: String(format: "%.1f hrs", insight.averageFastingHours)
                    )
                    insightRow(
                        icon: "number",
                        title: Strings.totalFasts,
                        value: "\(insight.fastingSessionCount)"
                    )
                    insightRow(
                        icon: DesignSystem.Icon.glucose,
                        title: Strings.averageGlucose,
                        value: String(format: "%.0f mg/dL", insight.averageGlucose)
                    )
                    insightRow(
                        icon: "target",
                        title: Strings.timeInRange,
                        value: String(format: "%.0f%%", insight.timeInRange * 100)
                    )

                    Divider()

                    // Trend indicator
                    HStack {
                        Image(systemName: trendIcon(insight.trend))
                            .foregroundStyle(trendColor(insight.trend))
                        Text(trendLabel(insight.trend))
                            .font(DesignSystem.Typography.caption)
                            .foregroundStyle(trendColor(insight.trend))
                        Spacer()
                    }
                }
            } else {
                Text(Strings.noGlucoseData)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                    .frame(maxWidth: .infinity, minHeight: 80)
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    private func insightRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(DesignSystem.Colors.glucose)
                .frame(width: 24)

            Text(title)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)

            Spacer()

            Text(value)
                .font(DesignSystem.Typography.caption)
                .fontWeight(.medium)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
        }
    }

    private func trendIcon(_ trend: WeeklyInsight.Trend) -> String {
        switch trend {
        case .improving: return "arrow.up.right.circle.fill"
        case .stable:    return "equal.circle.fill"
        case .declining: return "arrow.down.right.circle.fill"
        }
    }

    private func trendColor(_ trend: WeeklyInsight.Trend) -> Color {
        switch trend {
        case .improving: return DesignSystem.Colors.glucoseNormal
        case .stable:    return DesignSystem.Colors.interactive
        case .declining: return DesignSystem.Colors.warning
        }
    }

    private func trendLabel(_ trend: WeeklyInsight.Trend) -> String {
        switch trend {
        case .improving: return Strings.improving
        case .stable:    return Strings.stable
        case .declining: return Strings.declining
        }
    }
}
