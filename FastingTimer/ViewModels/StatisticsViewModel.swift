//
//  StatisticsViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class StatisticsViewModel {

    func currentStreak(from records: [FastingRecord]) -> Int {
        let completedDates = records
            .filter { $0.isCompleted }
            .map { $0.startDate.startOfDay }
            .sorted(by: >)

        guard !completedDates.isEmpty else { return 0 }

        let uniqueDates = Array(Set(completedDates)).sorted(by: >)
        var streak = 0
        var expectedDate = Date().startOfDay

        for date in uniqueDates {
            if date == expectedDate || date == Calendar.current.date(byAdding: .day, value: -1, to: expectedDate) {
                streak += 1
                expectedDate = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
            } else {
                break
            }
        }

        return streak
    }

    func longestStreak(from records: [FastingRecord]) -> Int {
        let completedDates = records
            .filter { $0.isCompleted }
            .map { $0.startDate.startOfDay }

        let uniqueDates = Array(Set(completedDates)).sorted()
        guard !uniqueDates.isEmpty else { return 0 }

        var longest = 1
        var current = 1

        for i in 1..<uniqueDates.count {
            let daysBetween = uniqueDates[i].daysFrom(uniqueDates[i - 1])
            if daysBetween == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }

        return longest
    }

    func totalCompletedFasts(from records: [FastingRecord]) -> Int {
        records.filter { $0.isCompleted }.count
    }

    func averageDuration(from records: [FastingRecord]) -> TimeInterval {
        let completed = records.filter { $0.isCompleted && $0.endDate != nil }
        guard !completed.isEmpty else { return 0 }

        let totalDuration = completed.reduce(0.0) { $0 + $1.actualDuration }
        return totalDuration / Double(completed.count)
    }

    /// Weekly fasting hours per day (0.0 if no completed fast that day).
    func weeklyData(from records: [FastingRecord]) -> [(date: Date, hours: Double)] {
        let calendar = Calendar.current
        let startOfWeek = Date().startOfWeek
        var data: [(date: Date, hours: Double)] = []

        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) else { continue }
            let dayRecords = records.filter { $0.startDate.isSameDay(as: date) && !$0.isActive }
            let totalHours = dayRecords.reduce(0.0) { $0 + $1.actualDuration / 3600.0 }
            data.append((date: date, hours: totalHours))
        }

        return data
    }

    func monthlyData(from records: [FastingRecord]) -> [(weekIndex: Int, count: Int)] {
        let calendar = Calendar.current
        let startOfMonth = Date().startOfMonth
        let range = calendar.range(of: .weekOfMonth, in: .month, for: startOfMonth) ?? 1..<2

        return range.map { weekIndex in
            let weekRecords = records.filter { record in
                calendar.component(.weekOfMonth, from: record.startDate) == weekIndex
                    && record.isCompleted
                    && calendar.isDate(record.startDate, equalTo: startOfMonth, toGranularity: .month)
            }
            return (weekIndex: weekIndex, count: weekRecords.count)
        }
    }
}
