//
//  InsightsViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct Insight: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let value: String
    let detail: String
    let color: Color
}

@MainActor
@Observable
final class InsightsViewModel {

    func generateInsights(from records: [FastingRecord]) -> [Insight] {
        let completed = records.filter { $0.isCompleted }
        guard !completed.isEmpty else { return [] }

        var insights: [Insight] = []

        if let bestDay = bestDayOfWeek(from: completed) {
            insights.append(bestDay)
        }
        if let plan = mostUsedPlan(from: completed) {
            insights.append(plan)
        }
        if let trend = durationTrend(from: completed) {
            insights.append(trend)
        }
        if let ketosis = ketosisTime(from: completed) {
            insights.append(ketosis)
        }
        if let rate = completionRate(from: records) {
            insights.append(rate)
        }
        if let total = totalFastingHours(from: completed) {
            insights.append(total)
        }

        return insights
    }

    // MARK: - Algorithms

    /// Best day of week by completion rate. Requires 7+ records.
    func bestDayOfWeek(from completed: [FastingRecord]) -> Insight? {
        guard completed.count >= 7 else { return nil }

        let calendar = Calendar.current
        var dayCounts: [Int: Int] = [:]
        for record in completed {
            let weekday = calendar.component(.weekday, from: record.startDate)
            dayCounts[weekday, default: 0] += 1
        }

        guard let best = dayCounts.max(by: { $0.value < $1.value }) else { return nil }

        let formatter = DateFormatter()
        let dayName = formatter.weekdaySymbols[best.key - 1]

        let totalForDay = best.value
        return Insight(
            icon: "calendar.circle.fill",
            title: "insightBestDay".localized(),
            value: dayName,
            detail: String(format: "insightBestDayDetail".localized(), totalForDay),
            color: DesignSystem.Colors.interactive
        )
    }

    /// Most used plan with completion percentage.
    func mostUsedPlan(from completed: [FastingRecord]) -> Insight? {
        guard completed.count >= 3 else { return nil }

        var planCounts: [String: Int] = [:]
        for record in completed {
            planCounts[record.planRawValue, default: 0] += 1
        }

        guard let best = planCounts.max(by: { $0.value < $1.value }) else { return nil }

        let percentage = Int(Double(best.value) / Double(completed.count) * 100)
        return Insight(
            icon: "star.circle.fill",
            title: "insightFavoritePlan".localized(),
            value: best.key,
            detail: String(format: "insightFavoritePlanDetail".localized(), percentage),
            color: DesignSystem.Colors.fastingActive
        )
    }

    /// Duration trend: last 7 days vs previous 7 days.
    func durationTrend(from completed: [FastingRecord]) -> Insight? {
        let calendar = Calendar.current
        let now = Date()
        guard let oneWeekAgo = calendar.date(byAdding: .day, value: -7, to: now),
              let twoWeeksAgo = calendar.date(byAdding: .day, value: -14, to: now) else { return nil }

        let recent = completed.filter { $0.startDate >= oneWeekAgo }
        let previous = completed.filter { $0.startDate >= twoWeeksAgo && $0.startDate < oneWeekAgo }

        guard !recent.isEmpty, !previous.isEmpty else { return nil }

        let recentAvg = recent.reduce(0.0) { $0 + $1.actualDuration } / Double(recent.count)
        let previousAvg = previous.reduce(0.0) { $0 + $1.actualDuration } / Double(previous.count)

        guard previousAvg > 0 else { return nil }

        let changePercent = Int(((recentAvg - previousAvg) / previousAvg) * 100)
        let isPositive = changePercent >= 0

        return Insight(
            icon: isPositive ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill",
            title: "insightDurationTrend".localized(),
            value: "\(isPositive ? "+" : "")\(changePercent)%",
            detail: "insightDurationTrendDetail".localized(),
            color: isPositive ? DesignSystem.Colors.fastingActive : DesignSystem.Colors.eatingWindow
        )
    }

    /// Hours spent past 12h threshold (ketosis zone) this week.
    func ketosisTime(from completed: [FastingRecord]) -> Insight? {
        let calendar = Calendar.current
        let startOfWeek = Date().startOfWeek

        let thisWeek = completed.filter {
            calendar.isDate($0.startDate, equalTo: startOfWeek, toGranularity: .weekOfYear)
            || $0.startDate >= startOfWeek
        }

        let ketosisThreshold: TimeInterval = 12 * 3600
        let totalKetosisSeconds = thisWeek.reduce(0.0) { total, record in
            total + max(0, record.actualDuration - ketosisThreshold)
        }

        guard totalKetosisSeconds > 0 else { return nil }

        let hours = Int(totalKetosisSeconds / 3600)
        return Insight(
            icon: "leaf.circle.fill",
            title: "insightKetosisTime".localized(),
            value: String(format: "insightKetosisTimeValue".localized(), hours),
            detail: "insightKetosisTimeDetail".localized(),
            color: Color(red: 0.20, green: 0.78, blue: 0.35)
        )
    }

    /// Overall completion rate.
    func completionRate(from allRecords: [FastingRecord]) -> Insight? {
        let nonActive = allRecords.filter { !$0.isActive }
        guard !nonActive.isEmpty else { return nil }

        let completedCount = nonActive.filter { $0.isCompleted }.count
        let rate = Int(Double(completedCount) / Double(nonActive.count) * 100)

        return Insight(
            icon: "percent",
            title: "insightCompletionRate".localized(),
            value: "\(rate)%",
            detail: String(format: "insightCompletionRateDetail".localized(), completedCount, nonActive.count),
            color: rate >= 70 ? DesignSystem.Colors.fastingActive : DesignSystem.Colors.eatingWindow
        )
    }

    /// Total accumulated fasting hours.
    func totalFastingHours(from completed: [FastingRecord]) -> Insight? {
        let totalSeconds = completed.reduce(0.0) { $0 + $1.actualDuration }
        let hours = Int(totalSeconds / 3600)
        guard hours > 0 else { return nil }

        return Insight(
            icon: "clock.fill",
            title: "insightTotalHours".localized(),
            value: String(format: "insightTotalHoursValue".localized(), hours),
            detail: "insightTotalHoursDetail".localized(),
            color: DesignSystem.Colors.interactive
        )
    }
}
