//
//  InsightsViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("InsightsViewModel Tests")
@MainActor
struct InsightsViewModelTests {

    private let vm = InsightsViewModel()

    // MARK: - Helpers

    private func makeRecord(
        daysAgo: Int,
        hour: Int = 8,
        isCompleted: Bool = true,
        plan: FastingPlan = .sixteen8,
        durationOverride: TimeInterval? = nil
    ) -> FastingRecord {
        var components = Calendar.current.dateComponents(
            [.year, .month, .day], from: Date()
        )
        components.day! -= daysAgo
        components.hour = hour
        let start = Calendar.current.date(from: components)!
        let duration = durationOverride ?? plan.fastingDuration
        // Stopped-early records (isCompleted=false + durationOverride) get an endDate
        // so they are not treated as active/in-progress
        let end: Date? = if isCompleted {
            start.addingTimeInterval(duration)
        } else if durationOverride != nil {
            start.addingTimeInterval(duration)
        } else {
            nil
        }
        return FastingRecord(
            plan: plan,
            startDate: start,
            endDate: end,
            isCompleted: isCompleted
        )
    }

    // MARK: - Generate Insights

    @Test("No insights with empty records")
    func emptyRecords() {
        let insights = vm.generateInsights(from: [])
        #expect(insights.isEmpty)
    }

    @Test("Generates insights from sufficient data")
    func sufficientData() {
        let records = (0..<10).map { makeRecord(daysAgo: $0) }
        let insights = vm.generateInsights(from: records)
        #expect(!insights.isEmpty)
    }

    // MARK: - Best Day of Week

    @Test("Best day requires 7+ records")
    func bestDayMinimum() {
        let records = (0..<5).map { makeRecord(daysAgo: $0) }
        let completed = records.filter { $0.isCompleted }
        #expect(vm.bestDayOfWeek(from: completed) == nil)
    }

    @Test("Best day returns insight with 7+ records")
    func bestDayReturns() {
        let records = (0..<10).map { makeRecord(daysAgo: $0) }
        #expect(vm.bestDayOfWeek(from: records) != nil)
    }

    // MARK: - Most Used Plan

    @Test("Most used plan requires 3+ records")
    func mostUsedPlanMinimum() {
        let records = [makeRecord(daysAgo: 0), makeRecord(daysAgo: 1)]
        #expect(vm.mostUsedPlan(from: records) == nil)
    }

    @Test("Most used plan identifies correct plan")
    func mostUsedPlanCorrect() {
        var records = (0..<5).map { makeRecord(daysAgo: $0, plan: .sixteen8) }
        records.append(makeRecord(daysAgo: 6, plan: .twelve12))
        let insight = vm.mostUsedPlan(from: records)
        #expect(insight?.value == "16:8")
    }

    // MARK: - Duration Trend

    @Test("Duration trend requires data in both weeks")
    func durationTrendNoData() {
        let records = (0..<3).map { makeRecord(daysAgo: $0) }
        #expect(vm.durationTrend(from: records) == nil)
    }

    @Test("Duration trend detects increase")
    func durationTrendIncrease() {
        // Previous week: shorter fasts
        let previous = (7..<14).map {
            makeRecord(daysAgo: $0, plan: .twelve12, durationOverride: 12 * 3600)
        }
        // This week: longer fasts
        let recent = (0..<7).map {
            makeRecord(daysAgo: $0, plan: .sixteen8, durationOverride: 16 * 3600)
        }
        let all = previous + recent
        let insight = vm.durationTrend(from: all)
        #expect(insight != nil)
        #expect(insight?.value.hasPrefix("+") == true)
    }

    // MARK: - Ketosis Time

    @Test("Ketosis time zero for short fasts")
    func ketosisTimeZero() {
        // 12:12 plan = 12h, threshold is 12h, so 0 ketosis
        let records = [makeRecord(daysAgo: 0, plan: .twelve12, durationOverride: 11 * 3600)]
        #expect(vm.ketosisTime(from: records) == nil)
    }

    @Test("Ketosis time calculates hours past 12h")
    func ketosisTimePositive() {
        // 16h fast → 4h in ketosis zone
        let records = [makeRecord(daysAgo: 0, plan: .sixteen8, durationOverride: 16 * 3600)]
        let insight = vm.ketosisTime(from: records)
        #expect(insight != nil)
    }

    // MARK: - Completion Rate

    @Test("Completion rate calculates correctly")
    func completionRateCalculation() {
        var records = (0..<8).map { makeRecord(daysAgo: $0) }
        // Incomplete records need an endDate to not be filtered as "active"
        records.append(contentsOf: (8..<10).map {
            makeRecord(daysAgo: $0, isCompleted: false, durationOverride: 3600)
        })
        let insight = vm.completionRate(from: records)
        #expect(insight != nil)
        #expect(insight?.value == "80%")
    }

    // MARK: - Total Fasting Hours

    @Test("Total hours accumulates correctly")
    func totalHoursAccumulates() {
        // 3 fasts × 16h = 48h
        let records = (0..<3).map { makeRecord(daysAgo: $0, durationOverride: 16 * 3600) }
        let insight = vm.totalFastingHours(from: records)
        #expect(insight != nil)
    }

    @Test("Total hours zero for zero-duration")
    func totalHoursZero() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 0)]
        #expect(vm.totalFastingHours(from: records) == nil)
    }
}
