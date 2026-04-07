//
//  HealthInsightsView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

struct HealthInsightsView: View {
    let healthKitService: HealthKitService
    @Query(sort: \FastingRecord.startDate, order: .reverse) private var fastingRecords: [FastingRecord]
    @Query(sort: \GlucoseEntry.date, order: .reverse) private var manualGlucoseEntries: [GlucoseEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            // Header
            HStack {
                Image(systemName: DesignSystem.Icon.heart)
                    .foregroundStyle(DesignSystem.Colors.health)
                Text(Strings.healthInsights)
                    .font(DesignSystem.Typography.subtitle)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)
            }

            if !healthKitService.isAuthorized && manualGlucoseEntries.isEmpty {
                healthKitPrompt
            } else {
                if healthKitService.weightEntries.isEmpty && !hasAnyGlucoseData {
                    noDataView
                }
                if !healthKitService.weightEntries.isEmpty {
                    WeightInsightContent(healthKitService: healthKitService)
                }
                if hasAnyGlucoseData {
                    GlucoseInsightContent(
                        healthKitService: healthKitService,
                        manualGlucoseEntries: manualGlucoseEntries,
                        fastingRecords: fastingRecords,
                        readings: unifiedReadings
                    )
                }
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Component.StatCard.cornerRadius))
    }

    // MARK: - HealthKit Authorization Prompt

    private var healthKitPrompt: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            Text(Strings.healthKitPrompt)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                Task { await healthKitService.requestAuthorization() }
            } label: {
                HStack {
                    Image(systemName: DesignSystem.Icon.heart)
                    Text(Strings.connectHealthKit)
                }
                .font(DesignSystem.Typography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding(.horizontal, DesignSystem.Spacing.lg)
                .padding(.vertical, DesignSystem.Spacing.sm)
                .background(DesignSystem.Colors.health.opacity(0.8))
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignSystem.Spacing.sm)
    }

    // MARK: - No Data

    private var noDataView: some View {
        Text(Strings.noWeightData)
            .font(DesignSystem.Typography.body)
            .foregroundStyle(DesignSystem.Colors.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.md)
    }

    // MARK: - Helpers

    private var hasAnyGlucoseData: Bool {
        healthKitService.hasGlucoseData || !manualGlucoseEntries.isEmpty
    }

    private var unifiedReadings: [GlucoseReading] {
        UnifiedGlucoseProvider.merge(
            healthKit: healthKitService.glucoseReadings,
            manual: manualGlucoseEntries.map { $0.toGlucoseReading() }
        )
    }
}
