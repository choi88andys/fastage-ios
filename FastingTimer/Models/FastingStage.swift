//
//  FastingStage.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Represents the physiological stages during a fasting period.
/// Based on peer-reviewed research on metabolic switching during intermittent fasting.
enum FastingStage: Int, CaseIterable {
    case fed = 0
    case earlyFasting = 1
    case fatBurning = 2
    case ketosis = 3
    case deepKetosis = 4
    case autophagy = 5
    case deepAutophagy = 6

    // MARK: - Stage Thresholds (hours)

    var startHour: Double {
        switch self {
        case .fed:            return 0
        case .earlyFasting:   return 4
        case .fatBurning:     return 8
        case .ketosis:        return 12
        case .deepKetosis:    return 14
        case .autophagy:      return 18
        case .deepAutophagy:  return 24
        }
    }

    var endHour: Double {
        switch self {
        case .fed:            return 4
        case .earlyFasting:   return 8
        case .fatBurning:     return 12
        case .ketosis:        return 14
        case .deepKetosis:    return 18
        case .autophagy:      return 24
        case .deepAutophagy:  return 48
        }
    }

    // MARK: - Display

    var titleKey: String {
        switch self {
        case .fed:            return "stageFed"
        case .earlyFasting:   return "stageEarlyFasting"
        case .fatBurning:     return "stageFatBurning"
        case .ketosis:        return "stageKetosis"
        case .deepKetosis:    return "stageDeepKetosis"
        case .autophagy:      return "stageAutophagy"
        case .deepAutophagy:  return "stageDeepAutophagy"
        }
    }

    var descriptionKey: String {
        switch self {
        case .fed:            return "stageFedDesc"
        case .earlyFasting:   return "stageEarlyFastingDesc"
        case .fatBurning:     return "stageFatBurningDesc"
        case .ketosis:        return "stageKetosisDesc"
        case .deepKetosis:    return "stageDeepKetosisDesc"
        case .autophagy:      return "stageAutophagyDesc"
        case .deepAutophagy:  return "stageDeepAutophagyDesc"
        }
    }

    var title: String { titleKey.localized() }
    var description: String { descriptionKey.localized() }

    var icon: String {
        switch self {
        case .fed:            return "fork.knife"
        case .earlyFasting:   return "bolt.fill"
        case .fatBurning:     return "flame.fill"
        case .ketosis:        return "leaf.fill"
        case .deepKetosis:    return "bolt.heart.fill"
        case .autophagy:      return "arrow.3.trianglepath"
        case .deepAutophagy:  return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .fed:            return Color.orange
        case .earlyFasting:   return Color(red: 0.95, green: 0.68, blue: 0.0)
        case .fatBurning:     return Color(red: 0.85, green: 0.55, blue: 0.0)
        case .ketosis:        return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .deepKetosis:    return Color(red: 0.0, green: 0.70, blue: 0.45)
        case .autophagy:      return Color(red: 0.0, green: 0.48, blue: 1.0)
        case .deepAutophagy:  return Color(red: 0.69, green: 0.32, blue: 0.87)
        }
    }

    // MARK: - Progress within this stage (0.0 → 1.0)

    func progress(elapsedHours: Double) -> Double {
        let duration = endHour - startHour
        guard duration > 0 else { return 1.0 }
        return min(max((elapsedHours - startHour) / duration, 0), 1.0)
    }

    // MARK: - Factory

    static func stage(for elapsedHours: Double) -> FastingStage {
        for stage in FastingStage.allCases.reversed() {
            if elapsedHours >= stage.startHour {
                return stage
            }
        }
        return .fed
    }

    var nextStage: FastingStage? {
        FastingStage(rawValue: rawValue + 1)
    }

    var hoursUntilNext: Double? {
        nextStage.map { $0.startHour - startHour }
    }
}
