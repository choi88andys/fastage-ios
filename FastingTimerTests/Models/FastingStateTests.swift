//
//  FastingStateTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("FastingState Tests")
struct FastingStateTests {

    @Test("Empty state has correct defaults")
    func emptyState() {
        let state = FastingState.empty
        #expect(state.isActive == false)
        #expect(state.planRawValue == "16:8")
        #expect(state.startDate == nil)
        #expect(state.targetDuration == 0)
    }

    @Test("State is encodable and decodable")
    func codable() throws {
        let now = Date()
        let state = FastingState(
            isActive: true,
            planRawValue: "18:6",
            startDate: now,
            targetDuration: 18 * 3600
        )

        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(FastingState.self, from: data)

        #expect(decoded.isActive == true)
        #expect(decoded.planRawValue == "18:6")
        #expect(decoded.targetDuration == 18 * 3600)
        #expect(decoded.startDate != nil)
    }

    @Test("State encodes nil startDate correctly")
    func nilStartDate() throws {
        let state = FastingState(
            isActive: false,
            planRawValue: "16:8",
            startDate: nil,
            targetDuration: 0
        )

        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(FastingState.self, from: data)

        #expect(decoded.startDate == nil)
        #expect(decoded.isActive == false)
    }

    @Test("State works with all plan raw values")
    func allPlanRawValues() throws {
        let planRawValues = ["16:8", "18:6", "20:4", "23:1"]

        for rawValue in planRawValues {
            let state = FastingState(
                isActive: true,
                planRawValue: rawValue,
                startDate: Date(),
                targetDuration: 3600
            )

            let data = try JSONEncoder().encode(state)
            let decoded = try JSONDecoder().decode(FastingState.self, from: data)
            #expect(decoded.planRawValue == rawValue)
        }
    }
}
