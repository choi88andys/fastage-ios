//
//  WeightInsightContent.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import Charts

/// Weight data section within Health Insights: latest value, monthly change, and trend chart.
struct WeightInsightContent: View {
    let healthKitService: HealthKitService
    @ScaledMetric(relativeTo: .body) private var chartHeight: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            if let latest = healthKitService.latestWeight {
                HStack {
                    VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                        Text(Strings.currentWeight)
                            .font(DesignSystem.Typography.caption)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                        Text(String(format: "%.1f kg", latest))
                            .font(DesignSystem.Typography.statNumber)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)
                    }

                    Spacer()

                    if let change = healthKitService.weightChangeInPeriod {
                        VStack(alignment: .trailing, spacing: DesignSystem.Spacing.xxs) {
                            Text(Strings.monthlyChange)
                                .font(DesignSystem.Typography.caption)
                                .foregroundStyle(DesignSystem.Colors.textSecondary)
                            HStack(spacing: DesignSystem.Spacing.xxs) {
                                Image(systemName: change <= 0 ? "arrow.down.right" : "arrow.up.right")
                                Text(String(format: "%+.1f kg", change))
                            }
                            .font(DesignSystem.Typography.subtitle)
                            .foregroundStyle(change <= 0 ? DesignSystem.Colors.fastingActive : DesignSystem.Colors.eatingWindow)
                        }
                    }
                }
            }

            if healthKitService.weightEntries.count >= 2 {
                weightChart
                    .frame(height: chartHeight)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(weightChartAccessibilityLabel)
            }
        }
    }

    // MARK: - Chart

    private var weightChart: some View {
        Chart(healthKitService.weightEntries) { entry in
            LineMark(
                x: .value("Date", entry.date),
                y: .value("Weight", entry.weightKg)
            )
            .foregroundStyle(DesignSystem.Colors.fastingActive)
            .interpolationMethod(.monotone)

            AreaMark(
                x: .value("Date", entry.date),
                y: .value("Weight", entry.weightKg)
            )
            .foregroundStyle(
                .linearGradient(
                    colors: [
                        DesignSystem.Colors.fastingActive.opacity(0.2),
                        DesignSystem.Colors.fastingActive.opacity(0.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .interpolationMethod(.monotone)
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 2)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
    }

    private var weightChartAccessibilityLabel: String {
        let entries = healthKitService.weightEntries
        let weights = entries.map(\.weightKg)
        let min = weights.min() ?? 0
        let max = weights.max() ?? 0
        return String(
            format: "%@, %d %@, %.1f–%.1f kg",
            Strings.accessibilityWeightChart,
            entries.count, Strings.days,
            min, max
        )
    }
}
