//
//  GlucoseStatsView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Statistics dashboard showing TIR, CV%, averages, fasting/eating split.
struct GlucoseStatsView: View {
    let glucoseViewModel: GlucoseViewModel
    @State private var selectedPeriod: Period = .sevenDays

    enum Period: Int, CaseIterable, Identifiable {
        case sevenDays = 7
        case fourteenDays = 14
        case thirtyDays = 30

        var id: Int { rawValue }

        var label: String {
            switch self {
            case .sevenDays:    return Strings.sevenDays
            case .fourteenDays: return Strings.fourteenDays
            case .thirtyDays:   return Strings.thirtyDays
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            HStack {
                Label(Strings.glucoseStats, systemImage: DesignSystem.Icon.glucose)
                    .font(DesignSystem.Typography.subtitle)

                Spacer()

                Picker("", selection: $selectedPeriod) {
                    ForEach(Period.allCases) { period in
                        Text(period.label).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }

            if let stats = glucoseViewModel.stats {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DesignSystem.Spacing.md) {
                    statCard(
                        title: Strings.averageGlucose,
                        value: String(format: "%.0f", stats.averageGlucose),
                        unit: Strings.glucoseUnit,
                        color: colorForAverage(stats.averageGlucose)
                    )
                    statCard(
                        title: Strings.timeInRange,
                        value: String(format: "%.0f%%", stats.timeInRange * 100),
                        unit: "70-140",
                        color: tirColor(stats.timeInRange)
                    )
                    statCard(
                        title: Strings.glucoseVariability,
                        value: String(format: "%.1f%%", stats.coefficientOfVariation),
                        unit: "CV",
                        color: cvColor(stats.coefficientOfVariation)
                    )
                    statCard(
                        title: Strings.fastingAverage,
                        value: stats.fastingAverage.map { String(format: "%.0f", $0) } ?? "—",
                        unit: Strings.glucoseUnit,
                        color: DesignSystem.Colors.fastingActive
                    )
                }
            } else if glucoseViewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                Text(Strings.noGlucoseData)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                    .frame(maxWidth: .infinity, minHeight: 120)
            }
        }
        .onChange(of: selectedPeriod) { _, newPeriod in
            Task {
                await glucoseViewModel.fetchAndComputeStats(days: newPeriod.rawValue)
            }
        }
        .task {
            await glucoseViewModel.fetchAndComputeStats(days: selectedPeriod.rawValue)
        }
    }

    private func statCard(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
            Text(title)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)

            HStack(alignment: .lastTextBaseline, spacing: DesignSystem.Spacing.xxs) {
                Text(value)
                    .font(DesignSystem.Typography.title)
                    .foregroundStyle(color)

                Text(unit)
                    .font(DesignSystem.Typography.small)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    private func colorForAverage(_ avg: Double) -> Color {
        switch GlucoseRange(mgDL: avg) {
        case .low, .high: return DesignSystem.Colors.destructive
        case .normal:     return DesignSystem.Colors.glucoseNormal
        case .elevated:   return DesignSystem.Colors.glucoseElevated
        }
    }

    private func tirColor(_ tir: Double) -> Color {
        if tir >= 0.7 { return DesignSystem.Colors.glucoseNormal }
        if tir >= 0.5 { return DesignSystem.Colors.glucoseElevated }
        return DesignSystem.Colors.destructive
    }

    private func cvColor(_ cv: Double) -> Color {
        if cv < 20 { return DesignSystem.Colors.glucoseNormal }
        if cv < 36 { return DesignSystem.Colors.glucoseElevated }
        return DesignSystem.Colors.destructive
    }
}
