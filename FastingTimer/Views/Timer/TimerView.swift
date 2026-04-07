//
//  TimerView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

struct TimerView: View {
    @Bindable var viewModel: FastingTimerViewModel
    let storeKitService: StoreKitService
    let healthKitService: HealthKitService
    @Environment(\.modelContext) private var modelContext
    @State private var showPaywall = false
    @State private var showGlucoseEntry = false
    @Query(sort: \GlucoseEntry.date, order: .reverse) private var recentGlucoseEntries: [GlucoseEntry]
    @Query(sort: \FastingRecord.startDate, order: .reverse) private var records: [FastingRecord]
    @ScaledMetric(relativeTo: .title) private var moonIconSize: CGFloat = 32

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: DesignSystem.Spacing.xxl) {
                    Spacer(minLength: DesignSystem.Spacing.lg)

                    timerCircle

                    if storeKitService.isPremium, let latest = latestUnifiedReading {
                        TimerGlucoseBadge(
                            reading: latest,
                            isFasting: viewModel.isFasting,
                            currentStage: viewModel.currentStage,
                            glucoseTrend: healthKitService.glucoseTrendDirection,
                            minutesSinceLastReading: healthKitService.minutesSinceLastReading
                        )
                        .transition(.opacity.combined(with: .scale))
                    }

                    if viewModel.isFasting {
                        FastingStageView(elapsedTime: viewModel.elapsedTime)
                            .padding(.horizontal, DesignSystem.Spacing.xs)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))

                        if storeKitService.isPremium, let startDate = viewModel.fastingStartDate {
                            let merged = unifiedSessionReadings(since: startDate)
                            if !merged.isEmpty {
                                UnifiedGlucoseChartView(readings: merged)
                                    .padding(.horizontal, DesignSystem.Spacing.xs)
                            }
                        }

                        if storeKitService.isPremium {
                            Button {
                                showGlucoseEntry = true
                            } label: {
                                Label(Strings.addGlucose, systemImage: DesignSystem.Icon.glucose)
                                    .font(DesignSystem.Typography.caption)
                                    .foregroundStyle(DesignSystem.Colors.glucose)
                            }
                        }
                    }

                    PlanSelectorView(
                        selectedPlan: viewModel.selectedPlan,
                        isPremium: storeKitService.isPremium,
                        isDisabled: viewModel.isFasting,
                        onSelect: { viewModel.selectPlan($0) },
                        onPaywall: { showPaywall = true }
                    )

                    controlButton

                    if !viewModel.isFasting {
                        InsightsCarouselView(records: records)
                    }

                    if !viewModel.isFasting {
                        Text(Strings.privacyTagline)
                            .font(DesignSystem.Typography.small)
                            .foregroundStyle(DesignSystem.Colors.textTertiary)
                            .multilineTextAlignment(.center)
                    }

                    Spacer(minLength: DesignSystem.Spacing.lg)
                }
                .padding(.horizontal, DesignSystem.Layout.screenPadding)
            }
            .navigationTitle(Strings.tabTimer)
            .navigationBarTitleDisplayMode(.inline)
            .alert(Strings.stopFastingAlertTitle, isPresented: $viewModel.showStopAlert) {
                Button(Strings.cancel, role: .cancel) {}
                Button(Strings.confirm, role: .destructive) {
                    viewModel.stopFasting(modelContext: modelContext)
                }
            } message: {
                Text(Strings.stopFastingAlertMessage)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(storeKitService: storeKitService)
            }
            .sheet(isPresented: $showGlucoseEntry) {
                GlucoseEntryView()
            }
        }
    }

    // MARK: - Glucose Helpers

    private var latestUnifiedReading: GlucoseReading? {
        let hkReadings = healthKitService.glucoseReadings
        let manualReadings = recentGlucoseEntries.map { $0.toGlucoseReading() }
        return UnifiedGlucoseProvider.merge(healthKit: hkReadings, manual: manualReadings).last
    }

    private func unifiedSessionReadings(since startDate: Date) -> [GlucoseReading] {
        let hkReadings = UnifiedGlucoseProvider.filter(
            healthKitService.glucoseReadings, since: startDate
        )
        let manualReadings = recentGlucoseEntries
            .filter { $0.date >= startDate }
            .sorted { $0.date < $1.date }
            .map { $0.toGlucoseReading() }
        return UnifiedGlucoseProvider.merge(healthKit: hkReadings, manual: manualReadings)
    }

    // MARK: - Timer Circle

    private var timerCircle: some View {
        TimelineView(.animation(minimumInterval: Values.timerUpdateInterval)) { _ in
            ZStack {
                CircularProgressView(
                    progress: viewModel.progress,
                    isActive: viewModel.isFasting,
                    isCompleted: viewModel.isCompleted
                )

                VStack(spacing: DesignSystem.Spacing.sm) {
                    if viewModel.isFasting {
                        Text(viewModel.isCompleted ? Strings.goalReached : Strings.fastingInProgress)
                            .font(DesignSystem.Typography.caption)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)

                        Text(viewModel.elapsedFormatted)
                            .font(DesignSystem.Typography.timerDisplay)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)
                            .contentTransition(.numericText())

                        if !viewModel.isCompleted {
                            Text(Strings.remaining)
                                .font(DesignSystem.Typography.caption)
                                .foregroundStyle(DesignSystem.Colors.textSecondary)

                            Text(viewModel.remainingFormatted)
                                .font(DesignSystem.Typography.timerLabel)
                                .foregroundStyle(DesignSystem.Colors.textSecondary)
                        }
                    } else {
                        Image(systemName: DesignSystem.Icon.moon)
                            .font(.system(size: moonIconSize))
                            .foregroundStyle(DesignSystem.Colors.fastingActive)

                        Text(viewModel.selectedPlan.displayName)
                            .font(DesignSystem.Typography.headline)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)

                        Text(Strings.startFasting)
                            .font(DesignSystem.Typography.caption)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(timerAccessibilityLabel)
            .accessibilityValue(viewModel.isFasting ? viewModel.elapsedFormatted : "")
        }
    }

    private var timerAccessibilityLabel: String {
        if viewModel.isFasting {
            if viewModel.isCompleted {
                return "\(Strings.goalReached). \(viewModel.elapsedFormatted)"
            } else {
                return "\(Strings.fastingInProgress). \(viewModel.elapsedFormatted). \(Strings.remaining) \(viewModel.remainingFormatted)"
            }
        } else {
            return "\(viewModel.selectedPlan.displayName). \(Strings.startFasting)"
        }
    }

    // MARK: - Control Button

    private var controlButton: some View {
        Group {
            if viewModel.isFasting {
                if viewModel.isCompleted {
                    TimerControlButton(title: Strings.completeFasting) {
                        viewModel.stopFasting(modelContext: modelContext)
                    }
                } else {
                    TimerControlButton(title: Strings.stopFasting, isDestructive: true) {
                        viewModel.showStopAlert = true
                    }
                }
            } else {
                TimerControlButton(title: Strings.startFasting) {
                    viewModel.startFasting(modelContext: modelContext)
                }
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.xxl)
    }
}
