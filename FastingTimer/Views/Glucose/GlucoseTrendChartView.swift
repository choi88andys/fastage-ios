//
//  GlucoseTrendChartView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import Charts

/// Line chart of glucose readings during a fasting session with stage background bands.
struct GlucoseTrendChartView: View {
    let readings: [GlucoseReading]
    let fastingStartDate: Date

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            Label(Strings.glucoseTrend, systemImage: DesignSystem.Icon.glucoseTrend)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)

            if readings.isEmpty {
                Text(Strings.noGlucoseData)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
            } else {
                Chart {
                    // Glucose range bands
                    RectangleMark(
                        yStart: .value("", Values.glucoseNormalMin),
                        yEnd: .value("", Values.glucoseNormalMax)
                    )
                    .foregroundStyle(DesignSystem.Colors.glucoseNormal.opacity(0.1))

                    RectangleMark(
                        yStart: .value("", Values.glucoseNormalMax),
                        yEnd: .value("", Values.glucoseElevatedMax)
                    )
                    .foregroundStyle(DesignSystem.Colors.glucoseElevated.opacity(0.08))

                    // Glucose line
                    ForEach(readings) { reading in
                        LineMark(
                            x: .value("Time", reading.displayTime),
                            y: .value("Glucose", reading.value)
                        )
                        .foregroundStyle(DesignSystem.Colors.glucose)
                        .interpolationMethod(.monotone)

                        PointMark(
                            x: .value("Time", reading.displayTime),
                            y: .value("Glucose", reading.value)
                        )
                        .foregroundStyle(colorForValue(reading.value))
                        .symbolSize(20)
                    }
                }
                .chartYScale(domain: chartYDomain)
                .chartXScale(domain: chartXDomain)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(date.formatted(xAxisFormat))
                                    .font(DesignSystem.Typography.small)
                            }
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: [70, 100, 140]) { value in
                        AxisGridLine(stroke: StrokeStyle(dash: [4, 4]))
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text("\(intValue)")
                                    .font(DesignSystem.Typography.small)
                            }
                        }
                    }
                }
                .frame(height: 180)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(chartAccessibilityLabel)
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    private var spansMultipleDays: Bool {
        guard let first = readings.first?.displayTime,
              let last = readings.last?.displayTime else { return false }
        return last.timeIntervalSince(first) > 86_400
    }

    private var xAxisFormat: Date.FormatStyle {
        if spansMultipleDays {
            return .dateTime.month(.abbreviated).day()
        }
        // Force 24h format — .hour(amPM: .omitted) only hides the label, not the 12h cycle
        var style = Date.FormatStyle.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
        style.locale = Locale(identifier: "en_GB")
        return style
    }

    private var chartXDomain: ClosedRange<Date> {
        let times = readings.map(\.displayTime)
        guard let first = times.min(), let last = times.max() else {
            return Date()...Date()
        }
        // Add 5% padding on each side for visual breathing room
        let span = last.timeIntervalSince(first)
        let padding = max(span * 0.05, 60)
        return first.addingTimeInterval(-padding)...last.addingTimeInterval(padding)
    }

    private var chartYDomain: ClosedRange<Double> {
        let values = readings.map(\.value)
        let minVal = min((values.min() ?? 60) - 10, 50)
        let maxVal = max((values.max() ?? 160) + 10, 170)
        return minVal...maxVal
    }

    private var chartAccessibilityLabel: String {
        let values = readings.map(\.value)
        let avg = values.reduce(0, +) / Double(values.count)
        let min = values.min() ?? 0
        let max = values.max() ?? 0
        return String(
            format: "%@: %d %@, %@ %.0f, %@ %.0f–%.0f",
            Strings.glucoseTrend,
            readings.count, Strings.glucoseUnit,
            Strings.averageGlucose, avg,
            Strings.range, min, max
        )
    }

    private func colorForValue(_ value: Double) -> Color {
        switch GlucoseRange(mgDL: value) {
        case .low:      return DesignSystem.Colors.glucoseLow
        case .normal:   return DesignSystem.Colors.glucoseNormal
        case .elevated: return DesignSystem.Colors.glucoseElevated
        case .high:     return DesignSystem.Colors.glucoseHigh
        }
    }
}
