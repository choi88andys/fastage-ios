//
//  HistoryViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

@MainActor
@Observable
final class HistoryViewModel {
    var selectedMonth: Date = Date()
    var selectedDate: Date?
    var selectedRecord: FastingRecord?

    private let calendar = Calendar.current

    var displayedMonthString: String {
        selectedMonth.monthYearString
    }

    var isCurrentMonth: Bool {
        calendar.isDate(selectedMonth, equalTo: Date(), toGranularity: .month)
    }

    // MARK: - Navigation

    func previousMonth() {
        if let newDate = calendar.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = newDate
            selectedDate = nil
        }
    }

    func nextMonth() {
        guard !isCurrentMonth else { return }
        if let newDate = calendar.date(byAdding: .month, value: 1, to: selectedMonth) {
            selectedMonth = newDate
            selectedDate = nil
        }
    }

    func goToToday() {
        selectedMonth = Date()
        selectedDate = Date()
    }

    func selectDate(_ date: Date) {
        guard date <= Date() else { return }
        if selectedDate?.isSameDay(as: date) == true {
            selectedDate = nil
        } else {
            selectedDate = date
        }
    }

    // MARK: - Record Queries

    /// Exclude active (in-progress) records — they don't belong in history yet.
    private func finishedRecords(from allRecords: [FastingRecord]) -> [FastingRecord] {
        allRecords.filter { !$0.isActive }
    }

    func records(for date: Date, from allRecords: [FastingRecord]) -> [FastingRecord] {
        finishedRecords(from: allRecords).filter { $0.startDate.isSameDay(as: date) }
    }

    func hasRecord(on date: Date, from allRecords: [FastingRecord]) -> Bool {
        finishedRecords(from: allRecords).contains { $0.startDate.isSameDay(as: date) }
    }

    func isCompleted(on date: Date, from allRecords: [FastingRecord]) -> Bool {
        finishedRecords(from: allRecords).contains { $0.startDate.isSameDay(as: date) && $0.isCompleted }
    }

    func filteredRecords(from allRecords: [FastingRecord]) -> [FastingRecord] {
        let finished = finishedRecords(from: allRecords)
        if let date = selectedDate {
            return finished.filter { $0.startDate.isSameDay(as: date) }
        }
        return finished.filter {
            calendar.isDate($0.startDate, equalTo: selectedMonth, toGranularity: .month)
        }
    }

    // MARK: - Calendar Grid

    func daysInMonth() -> [Date] {
        let range = calendar.range(of: .day, in: .month, for: selectedMonth) ?? 1..<2
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)

        return range.compactMap { day -> Date? in
            var dateComponents = components
            dateComponents.day = day
            return calendar.date(from: dateComponents)
        }
    }

    func firstWeekdayOfMonth() -> Int {
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)
        guard let firstDay = calendar.date(from: components) else { return 1 }
        return calendar.component(.weekday, from: firstDay)
    }
}
