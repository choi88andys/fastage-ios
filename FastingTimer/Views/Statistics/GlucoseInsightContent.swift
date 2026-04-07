//
//  GlucoseInsightContent.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Glucose data section within Health Insights: latest badge, stats grid, and unified chart.
struct GlucoseInsightContent: View {
    let healthKitService: HealthKitService
    let manualGlucoseEntries: [GlucoseEntry]
    let fastingRecords: [FastingRecord]
    let readings: [GlucoseReading]

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            Divider()

            HStack {
                Image(systemName: DesignSystem.Icon.glucose)
                    .foregroundStyle(DesignSystem.Colors.glucose)
                Text(Strings.glucoseTrend)
                    .font(DesignSystem.Typography.subtitle)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)
            }

            latestBadge

            if !readings.isEmpty {
                let stats = GlucoseAnalyticsEngine.computeSplitStats(
                    readings: readings,
                    fastingRecords: fastingRecords
                )
                glucoseStatsGrid(stats: stats)
            }

            if readings.count >= 2 {
                UnifiedGlucoseChartView(readings: readings)
            }
        }
    }

    // MARK: - Latest Badge

    @ViewBuilder
    private var latestBadge: some View {
        if let latest = healthKitService.latestGlucose {
            glucoseLatestBadge(
                value: latest.valueMgDL,
                source: latest.source,
                trend: healthKitService.glucoseTrendDirection,
                minutesAgo: healthKitService.minutesSinceLastReading
            )
        } else if let latest = manualGlucoseEntries.first {
            glucoseLatestBadge(
                value: latest.value,
                source: latest.context.displayName,
                trend: .unknown,
                minutesAgo: nil
            )
        }
    }

    private func glucoseLatestBadge(
        value: Double, source: String, trend: GlucoseTrend, minutesAgo: Int?
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                Text(Strings.currentGlucose)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.xs) {
                    Text(String(format: "%.0f", value))
                        .font(DesignSystem.Typography.statNumber)
                        .foregroundStyle(DesignSystem.Colors.textPrimary)
                    Text(Strings.glucoseUnit)
                        .font(DesignSystem.Typography.caption)
                        .foregroundStyle(DesignSystem.Colors.textSecondary)
                    if trend != .unknown {
                        Image(systemName: trend.sfSymbol)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(trend.color)
                    }
                    if let mins = minutesAgo, mins >= 0, mins < 60 {
                        Text("\(mins)m")
                            .font(DesignSystem.Typography.small)
                            .foregroundStyle(DesignSystem.Colors.textTertiary)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: DesignSystem.Spacing.xxs) {
                Text(Strings.glucoseSource)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
                Text(source)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.glucose)
            }
        }
    }

    // MARK: - Stats Grid

    private func glucoseStatsGrid(stats: GlucoseAnalyticsEngine.GlucoseStats) -> some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: DesignSystem.Spacing.sm),
            GridItem(.flexible(), spacing: DesignSystem.Spacing.sm)
        ], spacing: DesignSystem.Spacing.sm) {
            glucoseStat(
                title: Strings.averageGlucose,
                value: String(format: "%.0f", stats.averageGlucose),
                unit: Strings.glucoseUnit,
                color: DesignSystem.Colors.glucose
            )
            glucoseStat(
                title: Strings.timeInRange,
                value: String(format: "%.0f%%", stats.timeInRange * 100),
                unit: nil,
                color: stats.timeInRange >= 0.7 ? DesignSystem.Colors.glucoseNormal : DesignSystem.Colors.glucoseElevated
            )
            glucoseStat(
                title: Strings.fastingAverage,
                value: String(format: "%.0f", stats.fastingAverage ?? 0),
                unit: Strings.glucoseUnit,
                color: DesignSystem.Colors.fastingActive
            )
            glucoseStat(
                title: Strings.eatingAverage,
                value: String(format: "%.0f", stats.eatingAverage ?? 0),
                unit: Strings.glucoseUnit,
                color: DesignSystem.Colors.eatingWindow
            )
        }
    }

    private func glucoseStat(title: String, value: String, unit: String?, color: Color) -> some View {
        VStack(spacing: DesignSystem.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
                if let unit {
                    Text(unit)
                        .font(DesignSystem.Typography.small)
                        .foregroundStyle(DesignSystem.Colors.textTertiary)
                }
            }
            Text(title)
                .font(DesignSystem.Typography.small)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
