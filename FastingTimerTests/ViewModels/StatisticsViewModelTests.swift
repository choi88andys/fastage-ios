//
//  StatisticsViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("StatisticsViewModel Tests")
@MainActor
struct StatisticsViewModelTests {

    private let vm = StatisticsViewModel()

    // MARK: - Helpers

    private func makeRecord(
        daysAgo: Int,
        isCompleted: Bool = true,
        plan: FastingPlan = .sixteen8
    ) -> FastingRecord {
        let start = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        let end = isCompleted ? start.addingTimeInterval(plan.fastingDuration) : nil
        return FastingRecord(
            plan: plan,
            startDate: start,
            endDate: end,
            isCompleted: isCompleted
        )
    }

    // MARK: - Current Streak

    @Test("Current streak with no records is 0")
    func currentStreakEmpty() {
        #expect(vm.currentStreak(from: []) == 0)
    }

    @Test("Current streak counts consecutive completed days")
    func currentStreakConsecutive() {
        let records = [
            makeRecord(daysAgo: 0),
            makeRecord(daysAgo: 1),
            makeRecord(daysAgo: 2),
        ]
        #expect(vm.currentStreak(from: records) == 3)
    }

    @Test("Current streak breaks on 2+ day gap")
    func currentStreakGap() {
        let records = [
            makeRecord(daysAgo: 0),
            makeRecord(daysAgo: 1),
            // Gap: days 2 and 3 missing
            makeRecord(daysAgo: 4),
        ]
        #expect(vm.currentStreak(from: records) == 2)
    }

    @Test("Current streak ignores incomplete records")
    func currentStreakIgnoresIncomplete() {
        let records = [
            makeRecord(daysAgo: 0, isCompleted: false),
            makeRecord(daysAgo: 1),
        ]
        // Day 0 is incomplete, so streak from today = 0
        // but day 1 is complete; streak should count from yesterday
        let streak = vm.currentStreak(from: records)
        #expect(streak <= 1)
    }

    // MARK: - Longest Streak

    @Test("Longest streak with no records is 0")
    func longestStreakEmpty() {
        #expect(vm.longestStreak(from: []) == 0)
    }

    @Test("Longest streak finds maximum consecutive run")
    func longestStreakFindsMax() {
        let records = [
            makeRecord(daysAgo: 10),
            makeRecord(daysAgo: 9),
            makeRecord(daysAgo: 8),
            makeRecord(daysAgo: 7),
            // Gap
            makeRecord(daysAgo: 1),
            makeRecord(daysAgo: 0),
        ]
        #expect(vm.longestStreak(from: records) == 4)
    }

    @Test("Longest streak with single record is 1")
    func longestStreakSingle() {
        #expect(vm.longestStreak(from: [makeRecord(daysAgo: 5)]) == 1)
    }

    // MARK: - Total Completed

    @Test("Total completed counts only completed records")
    func totalCompleted() {
        let records = [
            makeRecord(daysAgo: 0, isCompleted: true),
            makeRecord(daysAgo: 1, isCompleted: false),
            makeRecord(daysAgo: 2, isCompleted: true),
        ]
        #expect(vm.totalCompletedFasts(from: records) == 2)
    }

    // MARK: - Average Duration

    @Test("Average duration with no records is 0")
    func averageDurationEmpty() {
        #expect(vm.averageDuration(from: []) == 0)
    }

    @Test("Average duration calculates correctly")
    func averageDurationCalculation() {
        let record1 = FastingRecord(
            plan: .sixteen8,
            startDate: Date().addingTimeInterval(-20 * 3600),
            endDate: Date().addingTimeInterval(-4 * 3600),
            isCompleted: true
        )
        let record2 = FastingRecord(
            plan: .sixteen8,
            startDate: Date().addingTimeInterval(-50 * 3600),
            endDate: Date().addingTimeInterval(-40 * 3600),
            isCompleted: true
        )
        let avg = vm.averageDuration(from: [record1, record2])
        // record1 = 16h, record2 = 10h, avg = 13h = 46800s
        let expected = 13.0 * 3600
        #expect(abs(avg - expected) < 60) // within 1 minute tolerance
    }

    // MARK: - Weekly Data

    @Test("Weekly data has 7 entries")
    func weeklyDataSize() {
        let data = vm.weeklyData(from: [])
        #expect(data.count == 7)
    }

    @Test("Weekly data hours are zero with no records")
    func weeklyDataCounts() {
        let data = vm.weeklyData(from: [])
        let totalHours = data.reduce(0.0) { $0 + $1.hours }
        #expect(totalHours == 0)
    }
}
