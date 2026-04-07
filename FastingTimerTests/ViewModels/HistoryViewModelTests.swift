//
//  HistoryViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("HistoryViewModel Tests")
@MainActor
struct HistoryViewModelTests {

    // MARK: - Initial State

    @Test("Initial state defaults to current month")
    func initialState() {
        let vm = HistoryViewModel()
        #expect(vm.selectedDate == nil)
        #expect(vm.selectedRecord == nil)
        #expect(vm.isCurrentMonth == true)
    }

    // MARK: - Navigation

    @Test("Previous month navigates back")
    func previousMonth() {
        let vm = HistoryViewModel()
        let initialMonth = vm.selectedMonth
        vm.previousMonth()
        #expect(vm.selectedMonth < initialMonth)
        #expect(vm.selectedDate == nil)
    }

    @Test("Next month is blocked when already on current month")
    func nextMonthBlocked() {
        let vm = HistoryViewModel()
        let initialMonth = vm.selectedMonth
        vm.nextMonth()
        // Should not change since we're on current month
        #expect(Calendar.current.isDate(vm.selectedMonth, equalTo: initialMonth, toGranularity: .month))
    }

    @Test("Next month navigates forward after going back")
    func nextMonthAfterBack() {
        let vm = HistoryViewModel()
        vm.previousMonth()
        let afterBack = vm.selectedMonth
        vm.nextMonth()
        #expect(vm.selectedMonth > afterBack)
    }

    @Test("Go to today resets to current month")
    func goToToday() {
        let vm = HistoryViewModel()
        vm.previousMonth()
        vm.previousMonth()
        vm.goToToday()
        #expect(vm.isCurrentMonth == true)
        #expect(vm.selectedDate != nil)
    }

    // MARK: - Date Selection

    @Test("Select date sets selectedDate")
    func selectDate() {
        let vm = HistoryViewModel()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        vm.selectDate(yesterday)
        #expect(vm.selectedDate != nil)
    }

    @Test("Select same date toggles selection off")
    func selectSameDateToggles() {
        let vm = HistoryViewModel()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        vm.selectDate(yesterday)
        #expect(vm.selectedDate != nil)
        vm.selectDate(yesterday)
        #expect(vm.selectedDate == nil)
    }

    @Test("Cannot select future dates")
    func cannotSelectFuture() {
        let vm = HistoryViewModel()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        vm.selectDate(tomorrow)
        #expect(vm.selectedDate == nil)
    }

    // MARK: - Record Queries

    @Test("Records for date filters correctly")
    func recordsForDate() {
        let vm = HistoryViewModel()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        let records = [
            FastingRecord(plan: .sixteen8, startDate: today, endDate: today.addingTimeInterval(3600)),
            FastingRecord(plan: .sixteen8, startDate: yesterday, endDate: yesterday.addingTimeInterval(3600)),
            FastingRecord(plan: .twelve12, startDate: today, endDate: today.addingTimeInterval(3600)),
        ]

        let todayRecords = vm.records(for: today, from: records)
        #expect(todayRecords.count == 2)

        let yesterdayRecords = vm.records(for: yesterday, from: records)
        #expect(yesterdayRecords.count == 1)
    }

    @Test("hasRecord checks existence correctly")
    func hasRecord() {
        let vm = HistoryViewModel()
        let today = Date()
        let records = [FastingRecord(plan: .sixteen8, startDate: today, endDate: today.addingTimeInterval(3600))]

        #expect(vm.hasRecord(on: today, from: records))
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        #expect(!vm.hasRecord(on: yesterday, from: records))
    }

    @Test("isCompleted checks completion status")
    func isCompleted() {
        let vm = HistoryViewModel()
        let today = Date()
        let records = [
            FastingRecord(plan: .sixteen8, startDate: today, endDate: today.addingTimeInterval(57600), isCompleted: true),
        ]
        #expect(vm.isCompleted(on: today, from: records))
    }

    // MARK: - Calendar Grid

    @Test("Days in month returns correct count")
    func daysInMonth() {
        let vm = HistoryViewModel()
        let days = vm.daysInMonth()
        // Current month should have 28-31 days
        #expect(days.count >= 28 && days.count <= 31)
    }

    @Test("First weekday is between 1 and 7")
    func firstWeekday() {
        let vm = HistoryViewModel()
        let weekday = vm.firstWeekdayOfMonth()
        #expect(weekday >= 1 && weekday <= 7)
    }
}
