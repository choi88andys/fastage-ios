//
//  UnifiedGlucoseChartView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import Charts

/// Libre-style chart: CGM continuous line + manual entry dot markers overlaid.
struct UnifiedGlucoseChartView: View {
    let readings: [GlucoseReading]

    var body: some View {
        let (continuous, manual) = UnifiedGlucoseProvider.splitBySource(readings)

        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            chartLabel

            if readings.isEmpty {
                emptyState
            } else {
                Chart {
                    glucoseRangeBands

                    if continuous.count >= 2 {
                        ForEach(continuous) { reading in
                            LineMark(
                                x: .value("Time", reading.displayTime),
                                y: .value("Glucose", reading.value)
                            )
                            .foregroundStyle(DesignSystem.Colors.glucose)
                            .interpolationMethod(.monotone)

                            AreaMark(
                                x: .value("Time", reading.displayTime),
                                y: .value("Glucose", reading.value)
                            )
                            .foregroundStyle(
                                .linearGradient(
                                    colors: [
                                        DesignSystem.Colors.glucose.opacity(0.15),
                                        DesignSystem.Colors.glucose.opacity(0.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.monotone)
                        }
                    }

                    ForEach(continuous) { reading in
                        PointMark(
                            x: .value("Time", reading.displayTime),
                            y: .value("Glucose", reading.value)
                        )
                        .foregroundStyle(DesignSystem.Colors.glucose)
                        .symbolSize(20)
                    }

                    ForEach(manual) { reading in
                        PointMark(
                            x: .value("Time", reading.displayTime),
                            y: .value("Glucose", reading.value)
                        )
                        .foregroundStyle(colorForValue(reading.value))
                        .symbolSize(50)
                        .symbol(.diamond)

                        if continuous.count < 2 {
                            LineMark(
                                x: .value("Time", reading.displayTime),
                                y: .value("Glucose", reading.value)
                            )
                            .foregroundStyle(DesignSystem.Colors.glucose.opacity(0.5))
                            .interpolationMethod(.monotone)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        }
                    }
                }
                .chartYScale(domain: chartYDomain)
                .chartXScale(domain: chartXDomain)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: xAxisDesiredCount)) { value in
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
                .chartLegend(.hidden)
                .frame(height: 180)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(chartAccessibilityLabel)

                sourceLegend(hasCGM: !continuous.isEmpty, hasManual: !manual.isEmpty)
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    // MARK: - Subviews

    private var chartLabel: some View {
        Label(Strings.glucoseTrend, systemImage: DesignSystem.Icon.glucoseTrend)
            .font(DesignSystem.Typography.caption)
            .foregroundStyle(DesignSystem.Colors.textSecondary)
    }

    private var emptyState: some View {
        Text(Strings.noGlucoseData)
            .font(DesignSystem.Typography.caption)
            .foregroundStyle(DesignSystem.Colors.textTertiary)
            .frame(height: 180)
            .frame(maxWidth: .infinity)
    }

    @ChartContentBuilder
    private var glucoseRangeBands: some ChartContent {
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
    }

    func sourceLegend(hasCGM: Bool, hasManual: Bool) -> some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            if hasCGM {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(DesignSystem.Colors.glucose)
                        .frame(width: 16, height: 2)
                    Text(Strings.cgmSource)
                        .font(DesignSystem.Typography.small)
                        .foregroundStyle(DesignSystem.Colors.textTertiary)
                }
            }
            if hasManual {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 6))
                        .foregroundStyle(DesignSystem.Colors.glucoseNormal)
                    Text(Strings.manualEntry)
                        .font(DesignSystem.Typography.small)
                        .foregroundStyle(DesignSystem.Colors.textTertiary)
                }
            }
        }
    }
}
