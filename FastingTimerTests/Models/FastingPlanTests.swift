//
//  FastingPlanTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("FastingPlan Tests")
struct FastingPlanTests {

    @Test("All plans have correct fasting hours")
    func fastingHours() {
        #expect(FastingPlan.twelve12.fastingHours == 12)
        #expect(FastingPlan.fourteen10.fastingHours == 14)
        #expect(FastingPlan.sixteen8.fastingHours == 16)
        #expect(FastingPlan.eighteen6.fastingHours == 18)
        #expect(FastingPlan.twenty4.fastingHours == 20)
        #expect(FastingPlan.omad.fastingHours == 23)
    }

    @Test("All plans have correct eating hours")
    func eatingHours() {
        #expect(FastingPlan.twelve12.eatingHours == 12)
        #expect(FastingPlan.fourteen10.eatingHours == 10)
        #expect(FastingPlan.sixteen8.eatingHours == 8)
        #expect(FastingPlan.eighteen6.eatingHours == 6)
        #expect(FastingPlan.twenty4.eatingHours == 4)
        #expect(FastingPlan.omad.eatingHours == 1)
    }

    @Test("Fasting + eating hours equal 24")
    func totalHoursIs24() {
        for plan in FastingPlan.allCases {
            #expect(plan.fastingHours + plan.eatingHours == 24)
        }
    }

    @Test("Fasting duration is correct in seconds")
    func fastingDuration() {
        #expect(FastingPlan.sixteen8.fastingDuration == 16 * 3600)
        #expect(FastingPlan.omad.fastingDuration == 23 * 3600)
    }

    @Test("Free plans: 12:12, 14:10, 16:8; Premium plans: 18:6, 20:4, OMAD")
    func premiumRequirement() {
        #expect(FastingPlan.twelve12.requiresPremium == false)
        #expect(FastingPlan.fourteen10.requiresPremium == false)
        #expect(FastingPlan.sixteen8.requiresPremium == false)
        #expect(FastingPlan.eighteen6.requiresPremium == true)
        #expect(FastingPlan.twenty4.requiresPremium == true)
        #expect(FastingPlan.omad.requiresPremium == true)
    }

    @Test("Display name matches raw value")
    func displayName() {
        for plan in FastingPlan.allCases {
            #expect(plan.displayName == plan.rawValue)
        }
    }

    @Test("All plans are codable")
    func codable() throws {
        for plan in FastingPlan.allCases {
            let data = try JSONEncoder().encode(plan)
            let decoded = try JSONDecoder().decode(FastingPlan.self, from: data)
            #expect(decoded == plan)
        }
    }

    @Test("CaseIterable provides all 6 plans")
    func allCases() {
        #expect(FastingPlan.allCases.count == 6)
    }
}
