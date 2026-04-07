//
//  StatisticsView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

struct StatisticsView: View {
    @Query(sort: \FastingRecord.startDate, order: .reverse) private var allRecords: [FastingRecord]
    @State private var viewModel = StatisticsViewModel()

    /// Exclude active (in-progress) records from all statistics.
    private var records: [FastingRecord] {
        allRecords.filter { !$0.isActive }
    }
    let storeKitService: StoreKitService
    let healthKitService: HealthKitService
    @State private var showPaywall = false
    @ScaledMetric(relativeTo: .body) private var statIconSize: CGFloat = 20

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: DesignSystem.Spacing.lg) {
                        // FREE: Basic stats grid
                        statsGrid

                        // FREE: Weekly chart
                        weeklyChart

                        // FREE: Personal Insights
                        InsightsCarouselView(records: records)

                        // FREE: Achievements
                        AchievementsGridView(records: records)
                            .id("achievements")

                        // PREMIUM: Health Insights (unified glucose) + Glucose Log
                        if storeKitService.isPremium {
                            HealthInsightsView(healthKitService: healthKitService)
                                .id("healthInsights")
                            GlucoseLogDashboardView()
                                .id("glucoseLog")
                        } else {
                            premiumPreviewCard
                        }
                    }
                    .padding(.horizontal, DesignSystem.Layout.screenPadding)
                }
                #if DEV_MODE
                .onAppear {
                    let args = ProcessInfo.processInfo.arguments
                    if let idx = args.firstIndex(of: "-screenshotScrollTo"),
                       idx + 1 < args.count {
                        let anchor = args[idx + 1]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            withAnimation { proxy.scrollTo(anchor, anchor: .top) }
                        }
                    }
                }
                #endif
            }
            .navigationTitle(Strings.statistics)
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPaywall) {
                PaywallView(storeKitService: storeKitService)
            }
        }
    }

    private var statsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: DesignSystem.Spacing.md),
                GridItem(.flexible(), spacing: DesignSystem.Spacing.md)
            ],
            spacing: DesignSystem.Spacing.md
        ) {
            statCard(
                title: Strings.currentStreak,
                value: "\(viewModel.currentStreak(from: records))",
                unit: Strings.days,
                icon: DesignSystem.Icon.flame
            )
            statCard(
                title: Strings.longestStreak,
                value: "\(viewModel.longestStreak(from: records))",
                unit: Strings.days,
                icon: DesignSystem.Icon.star
            )
            statCard(
                title: Strings.totalFasts,
                value: "\(viewModel.totalCompletedFasts(from: records))",
                unit: nil,
                icon: DesignSystem.Icon.checkmark
            )
            statCard(
                title: Strings.averageDuration,
                value: viewModel.averageDuration(from: records).formattedHM,
                unit: nil,
                icon: DesignSystem.Icon.timer
            )
        }
    }

    private func statCard(title: String, value: String, unit: String?, icon: String) -> some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: statIconSize))
                .foregroundStyle(DesignSystem.Colors.fastingActive)

            Text(value)
                .font(DesignSystem.Typography.statNumber)
                .foregroundStyle(DesignSystem.Component.StatCard.valueColor)

            if let unit {
                Text(unit)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Component.StatCard.titleColor)
            }

            Text(title)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Component.StatCard.titleColor)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Component.StatCard.cornerRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(value)\(unit.map { " \($0)" } ?? "")")
    }

    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            Text(Strings.thisWeek)
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            StatChartView(data: viewModel.weeklyData(from: records))
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Component.StatCard.cornerRadius))
    }

    private var premiumPreviewCard: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: DesignSystem.Icon.glucose)
                .font(.system(size: 28))
                .foregroundStyle(DesignSystem.Colors.premium)

            Text(Strings.unlockGlucose)
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            Text(Strings.unlockGlucoseBody)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                showPaywall = true
            } label: {
                Text(Strings.upgradeToPremium)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.premium)
                    .padding(.horizontal, DesignSystem.Spacing.lg)
                    .padding(.vertical, DesignSystem.Spacing.sm)
                    .background(DesignSystem.Colors.premium.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.pill))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }
}
