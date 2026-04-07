//
//  InputValidator.swift
//  FastingTimer
//
//  Validates user input at data boundaries before persistence.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum InputValidator {

    enum ValidationError: LocalizedError {
        case glucoseOutOfRange(Double)
        case carbsOutOfRange(Double)
        case exerciseDurationOutOfRange(Double)
        case fastingDurationInvalid(TimeInterval)
        case dateInFuture(Date)
        case weightOutOfRange(Double)

        var errorDescription: String? {
            switch self {
            case .glucoseOutOfRange(let value):
                return "Glucose value \(Int(value)) mg/dL is outside valid range (\(Limits.glucoseMin)-\(Limits.glucoseMax))"
            case .carbsOutOfRange(let value):
                return "Carb value \(Int(value))g is outside valid range (0-\(Int(Limits.carbsMax)))"
            case .exerciseDurationOutOfRange(let value):
                return "Exercise duration \(Int(value)) minutes is outside valid range (\(Int(Limits.exerciseDurationMin))-\(Int(Limits.exerciseDurationMax)))"
            case .fastingDurationInvalid(let duration):
                return "Fasting duration \(Int(duration / 3600))h is invalid"
            case .dateInFuture(let date):
                return "Date \(date) is in the future"
            case .weightOutOfRange(let value):
                return "Weight \(value) kg is outside valid range (\(Limits.weightMin)-\(Limits.weightMax))"
            }
        }
    }

    // MARK: - Limits

    enum Limits {
        static let glucoseMin: Double = 20
        static let glucoseMax: Double = 600
        static let carbsMax: Double = 500
        static let exerciseDurationMin: Double = 1
        static let exerciseDurationMax: Double = 1440  // 24 hours
        static let fastingDurationMax: TimeInterval = 168 * 3600  // 7 days
        static let weightMin: Double = 20
        static let weightMax: Double = 500
    }

    // MARK: - Validation

    static func validateGlucose(_ value: Double) throws {
        guard value >= Limits.glucoseMin && value <= Limits.glucoseMax else {
            throw ValidationError.glucoseOutOfRange(value)
        }
    }

    static func validateCarbs(_ value: Double) throws {
        guard value >= 0 && value <= Limits.carbsMax else {
            throw ValidationError.carbsOutOfRange(value)
        }
    }

    static func validateExerciseDuration(_ minutes: Double) throws {
        guard minutes >= Limits.exerciseDurationMin && minutes <= Limits.exerciseDurationMax else {
            throw ValidationError.exerciseDurationOutOfRange(minutes)
        }
    }

    static func validateFastingDuration(_ duration: TimeInterval) throws {
        guard duration > 0 && duration <= Limits.fastingDurationMax else {
            throw ValidationError.fastingDurationInvalid(duration)
        }
    }

    static func validateDate(_ date: Date) throws {
        guard date <= Date() else {
            throw ValidationError.dateInFuture(date)
        }
    }

    static func validateWeight(_ kg: Double) throws {
        guard kg >= Limits.weightMin && kg <= Limits.weightMax else {
            throw ValidationError.weightOutOfRange(kg)
        }
    }
}
