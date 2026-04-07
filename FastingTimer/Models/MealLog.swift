//
//  MealLog.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: return "mealBreakfast".localized()
        case .lunch:     return "mealLunch".localized()
        case .dinner:    return "mealDinner".localized()
        case .snack:     return "mealSnack".localized()
        }
    }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch:     return "sun.max.fill"
        case .dinner:    return "moon.stars.fill"
        case .snack:     return "carrot.fill"
        }
    }
}

/// Meal record for correlating food intake with glucose response.
@Model
final class MealLog {
    var id: UUID
    var date: Date
    var mealTypeRawValue: String
    var carbsGrams: Double?
    var note: String
    var preMealGlucoseEntryId: UUID?
    var postMealGlucoseEntryId: UUID?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        mealType: MealType,
        carbsGrams: Double? = nil,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.mealTypeRawValue = mealType.rawValue
        self.carbsGrams = carbsGrams
        self.note = note
    }

    var mealType: MealType {
        MealType(rawValue: mealTypeRawValue) ?? .snack
    }
}
