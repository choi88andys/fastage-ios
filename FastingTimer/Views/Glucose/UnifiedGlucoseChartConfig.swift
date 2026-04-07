//
//  UnifiedGlucoseChartConfig.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Axis configuration, color mapping, and accessibility for UnifiedGlucoseChartView.
extension UnifiedGlucoseChartView {

    // MARK: - Axis Configuration

    var dataTimeSpan: TimeInterval {
        guard let first = readings.first?.displayTime,
              let last = readings.last?.displayTime else { return 0 }
        return last.timeIntervalSince(first)
    }

    var spansMultipleDays: Bool {
        dataTimeSpan > 86_400
    }

    var xAxisDesiredCount: Int {
        let days = dataTimeSpan / 86_400
        if days <= 1 { return 4 }
        if days <= 7 { return 5 }
        return 4
    }

    var xAxisFormat: Date.FormatStyle {
        if spansMultipleDays {
            return .dateTime.month(.abbreviated).day()
        }
        var style = Date.FormatStyle.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
        style.locale = Locale(identifier: "en_GB")
        return style
    }

    var chartXDomain: ClosedRange<Date> {
        let times = readings.map(\.displayTime)
        guard let first = times.min(), let last = times.max() else {
            return Date()...Date()
        }
        let span = last.timeIntervalSince(first)
        let padding = max(span * 0.05, 60)
        return first.addingTimeInterval(-padding)...last.addingTimeInterval(padding)
    }

    var chartYDomain: ClosedRange<Double> {
        let values = readings.map(\.value)
        let minVal = min((values.min() ?? 60) - 10, 50)
        let maxVal = max((values.max() ?? 160) + 10, 170)
        return minVal...maxVal
    }

    // MARK: - Helpers

    func colorForValue(_ value: Double) -> Color {
        switch GlucoseRange(mgDL: value) {
        case .low:      return DesignSystem.Colors.glucoseLow
        case .normal:   return DesignSystem.Colors.glucoseNormal
        case .elevated: return DesignSystem.Colors.glucoseElevated
        case .high:     return DesignSystem.Colors.glucoseHigh
        }
    }

    var chartAccessibilityLabel: String {
        let values = readings.map(\.value)
        guard !values.isEmpty else { return Strings.noGlucoseData }
        let avg = values.reduce(0, +) / Double(values.count)
        let min = values.min() ?? 0
        let max = values.max() ?? 0
        let (continuous, manual) = UnifiedGlucoseProvider.splitBySource(readings)
        return String(
            format: "%@: %d %@, %@ %.0f, %@ %.0f–%.0f, CGM %d, %@ %d",
            Strings.glucoseTrend,
            readings.count, Strings.glucoseUnit,
            Strings.averageGlucose, avg,
            Strings.range, min, max,
            continuous.count,
            Strings.manualEntry, manual.count
        )
    }
}
