//
//  FastingRecordTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("FastingRecord Tests")
struct FastingRecordTests {

    @Test("Record initializes with correct values")
    func initialization() {
        let now = Date()
        let record = FastingRecord(plan: .sixteen8, startDate: now)

        #expect(record.planRawValue == "16:8")
        #expect(record.startDate == now)
        #expect(record.endDate == nil)
        #expect(record.isCompleted == false)
        #expect(record.targetDuration == 16 * 3600)
    }

    @Test("Plan property returns correct FastingPlan")
    func planProperty() {
        let record = FastingRecord(plan: .eighteen6, startDate: Date())
        #expect(record.plan == .eighteen6)
    }

    @Test("Active record has no end date")
    func isActive() {
        let record = FastingRecord(plan: .sixteen8, startDate: Date())
        #expect(record.isActive == true)
    }

    @Test("Finished record is not active")
    func isNotActive() {
        let record = FastingRecord(
            plan: .sixteen8,
            startDate: Date().addingTimeInterval(-3600),
            endDate: Date(),
            isCompleted: true
        )
        #expect(record.isActive == false)
    }

    @Test("Actual duration calculates correctly for finished record")
    func actualDurationFinished() {
        let start = Date().addingTimeInterval(-7200) // 2 hours ago
        let end = Date()
        let record = FastingRecord(plan: .sixteen8, startDate: start, endDate: end)

        let diff = abs(record.actualDuration - 7200)
        #expect(diff < 1.0)
    }

    @Test("Completion rate is correct for partial fast")
    func completionRatePartial() {
        let start = Date().addingTimeInterval(-8 * 3600) // 8 hours ago
        let end = Date()
        let record = FastingRecord(plan: .sixteen8, startDate: start, endDate: end)

        let rate = record.completionRate
        #expect(rate > 0.49 && rate < 0.51) // ~50%
    }

    @Test("Completion rate caps at 1.0")
    func completionRateCapped() {
        let start = Date().addingTimeInterval(-20 * 3600) // 20 hours ago
        let end = Date()
        let record = FastingRecord(plan: .sixteen8, startDate: start, endDate: end)

        #expect(record.completionRate == 1.0)
    }

    @Test("Each record gets unique UUID")
    func uniqueIDs() {
        let record1 = FastingRecord(plan: .sixteen8, startDate: Date())
        let record2 = FastingRecord(plan: .sixteen8, startDate: Date())
        #expect(record1.id != record2.id)
    }

    @Test("All plan types create valid records")
    func allPlanTypes() {
        for plan in FastingPlan.allCases {
            let record = FastingRecord(plan: plan, startDate: Date())
            #expect(record.plan == plan)
            #expect(record.targetDuration == plan.fastingDuration)
        }
    }
}
