//
//  StatChartView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import Charts

struct StatChartView: View {
    let data: [(date: Date, hours: Double)]
    @ScaledMetric(relativeTo: .body) private var chartHeight: CGFloat = 150

    var body: some View {
        Chart(data, id: \.date) { item in
            BarMark(
                x: .value("Day", item.date, unit: .day),
                y: .value("Hours", item.hours)
            )
            .foregroundStyle(
                item.hours > 0
                    ? DesignSystem.Colors.fastingActive
                    : DesignSystem.Colors.fastingTrack
            )
            .cornerRadius(DesignSystem.Radius.badge / 2)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    .font(DesignSystem.Typography.small)
            }
        }
        .chartYScale(domain: 0...(max(maxHours, 4)))
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisValueLabel {
                    if let hours = value.as(Double.self) {
                        Text(hours < 1 && hours > 0
                             ? String(format: "%.1fh", hours)
                             : String(format: "%.0fh", hours))
                            .font(DesignSystem.Typography.small)
                    }
                }
            }
        }
        .frame(height: chartHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(chartAccessibilityLabel)
    }

    private var maxHours: Double {
        data.map(\.hours).max() ?? 0
    }

    private var chartAccessibilityLabel: String {
        let activeDays = data.filter { $0.hours > 0 }.count
        let totalHours = data.reduce(0.0) { $0 + $1.hours }
        return String(
            format: "%d %@, %.0f %@",
            activeDays, Strings.accessibilityActiveDays,
            totalHours, Strings.hours
        )
    }
}
