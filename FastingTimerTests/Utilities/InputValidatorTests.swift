//
//  InputValidatorTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("InputValidator Tests")
struct InputValidatorTests {

    // MARK: - Glucose

    @Test("Valid glucose passes")
    func validGlucose() throws {
        try InputValidator.validateGlucose(90)
        try InputValidator.validateGlucose(20)
        try InputValidator.validateGlucose(600)
    }

    @Test("Glucose below minimum throws")
    func glucoseBelowMin() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateGlucose(10)
        }
    }

    @Test("Glucose above maximum throws")
    func glucoseAboveMax() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateGlucose(700)
        }
    }

    // MARK: - Carbs

    @Test("Valid carbs passes")
    func validCarbs() throws {
        try InputValidator.validateCarbs(0)
        try InputValidator.validateCarbs(250)
        try InputValidator.validateCarbs(500)
    }

    @Test("Negative carbs throws")
    func negativeCarbs() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateCarbs(-1)
        }
    }

    @Test("Carbs above maximum throws")
    func carbsAboveMax() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateCarbs(501)
        }
    }

    // MARK: - Exercise Duration

    @Test("Valid exercise duration passes")
    func validExercise() throws {
        try InputValidator.validateExerciseDuration(1)
        try InputValidator.validateExerciseDuration(60)
        try InputValidator.validateExerciseDuration(1440)
    }

    @Test("Zero exercise duration throws")
    func zeroExercise() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateExerciseDuration(0)
        }
    }

    @Test("Exercise duration above 24h throws")
    func exerciseAboveMax() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateExerciseDuration(1441)
        }
    }

    // MARK: - Fasting Duration

    @Test("Valid fasting duration passes")
    func validFasting() throws {
        try InputValidator.validateFastingDuration(12 * 3600)
        try InputValidator.validateFastingDuration(168 * 3600)
    }

    @Test("Zero fasting duration throws")
    func zeroFasting() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateFastingDuration(0)
        }
    }

    @Test("Fasting beyond 7 days throws")
    func fastingBeyondMax() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateFastingDuration(169 * 3600)
        }
    }

    // MARK: - Date

    @Test("Past date passes")
    func pastDate() throws {
        try InputValidator.validateDate(Date().addingTimeInterval(-3600))
    }

    @Test("Future date throws")
    func futureDate() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateDate(Date().addingTimeInterval(3600))
        }
    }

    // MARK: - Weight

    @Test("Valid weight passes")
    func validWeight() throws {
        try InputValidator.validateWeight(70)
        try InputValidator.validateWeight(20)
        try InputValidator.validateWeight(500)
    }

    @Test("Weight below minimum throws")
    func weightBelowMin() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateWeight(10)
        }
    }

    @Test("Weight above maximum throws")
    func weightAboveMax() {
        #expect(throws: InputValidator.ValidationError.self) {
            try InputValidator.validateWeight(600)
        }
    }
}
