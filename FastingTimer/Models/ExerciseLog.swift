//
//  ExerciseLog.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

enum ExerciseType: String, Codable, CaseIterable, Identifiable {
    case walking = "walking"
    case running = "running"
    case cycling = "cycling"
    case strength = "strength"
    case yoga = "yoga"
    case swimming = "swimming"
    case hiit = "hiit"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .walking:  return "exerciseWalking".localized()
        case .running:  return "exerciseRunning".localized()
        case .cycling:  return "exerciseCycling".localized()
        case .strength: return "exerciseStrength".localized()
        case .yoga:     return "exerciseYoga".localized()
        case .swimming: return "exerciseSwimming".localized()
        case .hiit:     return "exerciseHIIT".localized()
        case .other:    return "exerciseOther".localized()
        }
    }

    var icon: String {
        switch self {
        case .walking:  return "figure.walk"
        case .running:  return "figure.run"
        case .cycling:  return "figure.outdoor.cycle"
        case .strength: return "dumbbell.fill"
        case .yoga:     return "figure.yoga"
        case .swimming: return "figure.pool.swim"
        case .hiit:     return "bolt.heart.fill"
        case .other:    return "figure.mixed.cardio"
        }
    }
}

enum ExerciseIntensity: String, Codable, CaseIterable, Identifiable {
    case light = "light"
    case moderate = "moderate"
    case intense = "intense"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .light:    return "intensityLight".localized()
        case .moderate: return "intensityModerate".localized()
        case .intense:  return "intensityIntense".localized()
        }
    }
}

/// Exercise record for correlating activity with glucose patterns.
@Model
final class ExerciseLog {
    var id: UUID
    var date: Date
    var exerciseTypeRawValue: String
    var intensityRawValue: String
    var durationMinutes: Double
    var note: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        exerciseType: ExerciseType,
        intensity: ExerciseIntensity = .moderate,
        durationMinutes: Double,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.exerciseTypeRawValue = exerciseType.rawValue
        self.intensityRawValue = intensity.rawValue
        self.durationMinutes = durationMinutes
        self.note = note
    }

    var exerciseType: ExerciseType {
        ExerciseType(rawValue: exerciseTypeRawValue) ?? .other
    }

    var intensity: ExerciseIntensity {
        ExerciseIntensity(rawValue: intensityRawValue) ?? .moderate
    }
}
