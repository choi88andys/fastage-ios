//
//  GlucoseEntry.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

/// Context tag for when the glucose reading was taken.
enum GlucoseContext: String, Codable, CaseIterable, Identifiable {
    case fasting = "fasting"
    case preMeal = "preMeal"
    case postMeal = "postMeal"
    case beforeSleep = "beforeSleep"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fasting:     return "glucoseContextFasting".localized()
        case .preMeal:     return "glucoseContextPreMeal".localized()
        case .postMeal:    return "glucoseContextPostMeal".localized()
        case .beforeSleep: return "glucoseContextBeforeSleep".localized()
        case .other:       return "glucoseContextOther".localized()
        }
    }

    var icon: String {
        switch self {
        case .fasting:     return "moon.fill"
        case .preMeal:     return "fork.knife"
        case .postMeal:    return "fork.knife.circle.fill"
        case .beforeSleep: return "bed.double.fill"
        case .other:       return "drop.fill"
        }
    }
}

/// Manually logged glucose reading stored in SwiftData.
@Model
final class GlucoseEntry {
    var id: UUID
    var value: Double
    var date: Date
    var contextRawValue: String
    var note: String

    init(
        id: UUID = UUID(),
        value: Double,
        date: Date = Date(),
        context: GlucoseContext = .other,
        note: String = ""
    ) {
        self.id = id
        self.value = value
        self.date = date
        self.contextRawValue = context.rawValue
        self.note = note
    }

    var context: GlucoseContext {
        GlucoseContext(rawValue: contextRawValue) ?? .other
    }

    var range: GlucoseRange {
        GlucoseRange(mgDL: value)
    }

    /// Convert to GlucoseReading for analytics engine compatibility.
    func toGlucoseReading() -> GlucoseReading {
        GlucoseReading(
            recordId: id.uuidString,
            systemTime: date,
            displayTime: date,
            value: value,
            trendRate: nil,
            trend: .unknown,
            unit: "mg/dL",
            rateUnit: nil,
            source: .manual
        )
    }
}
