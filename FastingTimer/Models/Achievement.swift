//
//  Achievement.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Milestone-based badges that reward fasting consistency and progression.
/// Unlock state is computed from FastingRecord history — no persistence needed.
enum Achievement: Int, CaseIterable, Identifiable {

    // Milestone
    case firstFast = 0
    case weekWarrior = 1
    case monthStrong = 2
    case centurion = 3

    // Stage
    case fatBurner = 10
    case ketosisExplorer = 11
    case autophagyMaster = 12

    // Consistency
    case earlyBird = 20
    case nightOwl = 21
    case perfectWeek = 22

    // Plan
    case levelUp = 30
    case planExplorer = 31

    // Duration
    case marathon = 40
    case halfDayHero = 41
    case ironWill = 42

    var id: Int { rawValue }

    // MARK: - Display

    var titleKey: String {
        switch self {
        case .firstFast:       return "achievementFirstFast"
        case .weekWarrior:     return "achievementWeekWarrior"
        case .monthStrong:     return "achievementMonthStrong"
        case .centurion:       return "achievementCenturion"
        case .fatBurner:       return "achievementFatBurner"
        case .ketosisExplorer: return "achievementKetosisExplorer"
        case .autophagyMaster: return "achievementAutophagyMaster"
        case .earlyBird:       return "achievementEarlyBird"
        case .nightOwl:        return "achievementNightOwl"
        case .perfectWeek:     return "achievementPerfectWeek"
        case .levelUp:         return "achievementLevelUp"
        case .planExplorer:    return "achievementPlanExplorer"
        case .marathon:        return "achievementMarathon"
        case .halfDayHero:     return "achievementHalfDayHero"
        case .ironWill:        return "achievementIronWill"
        }
    }

    var descriptionKey: String {
        "\(titleKey)Desc"
    }

    var title: String { titleKey.localized() }
    var description: String { descriptionKey.localized() }

    var icon: String {
        switch self {
        case .firstFast:       return "star.fill"
        case .weekWarrior:     return "flame.fill"
        case .monthStrong:     return "crown.fill"
        case .centurion:       return "trophy.fill"
        case .fatBurner:       return "flame.fill"
        case .ketosisExplorer: return "leaf.fill"
        case .autophagyMaster: return "arrow.3.trianglepath"
        case .earlyBird:       return "sunrise.fill"
        case .nightOwl:        return "moon.stars.fill"
        case .perfectWeek:     return "checkmark.seal.fill"
        case .levelUp:         return "arrow.up.circle.fill"
        case .planExplorer:    return "map.fill"
        case .marathon:        return "figure.run"
        case .halfDayHero:     return "bolt.heart.fill"
        case .ironWill:        return "shield.fill"
        }
    }

    var color: Color {
        switch self {
        case .firstFast:       return .orange
        case .weekWarrior:     return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .monthStrong:     return Color(red: 0.69, green: 0.32, blue: 0.87)
        case .centurion:       return Color(red: 0.95, green: 0.68, blue: 0.0)
        case .fatBurner:       return Color(red: 0.85, green: 0.55, blue: 0.0)
        case .ketosisExplorer: return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .autophagyMaster: return Color(red: 0.0, green: 0.48, blue: 1.0)
        case .earlyBird:       return Color(red: 1.0, green: 0.8, blue: 0.2)
        case .nightOwl:        return Color(red: 0.3, green: 0.3, blue: 0.8)
        case .perfectWeek:     return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .levelUp:         return Color(red: 0.0, green: 0.72, blue: 0.90)
        case .planExplorer:    return Color(red: 0.0, green: 0.72, blue: 0.90)
        case .marathon:        return Color(red: 0.69, green: 0.32, blue: 0.87)
        case .halfDayHero:     return Color(red: 0.0, green: 0.70, blue: 0.45)
        case .ironWill:        return Color(red: 0.85, green: 0.55, blue: 0.0)
        }
    }

    /// Threshold for unlock — used for progress calculation.
    var requirement: Int {
        switch self {
        case .firstFast:       return 1
        case .weekWarrior:     return 7
        case .monthStrong:     return 30
        case .centurion:       return 100
        case .fatBurner:       return 1
        case .ketosisExplorer: return 1
        case .autophagyMaster: return 1
        case .earlyBird:       return 5
        case .nightOwl:        return 5
        case .perfectWeek:     return 7
        case .levelUp:         return 1
        case .planExplorer:    return 3
        case .marathon:        return 1
        case .halfDayHero:     return 10
        case .ironWill:        return 5
        }
    }

    /// Category for grouping in the UI.
    var category: Category {
        switch self {
        case .firstFast, .weekWarrior, .monthStrong, .centurion:
            return .milestone
        case .fatBurner, .ketosisExplorer, .autophagyMaster:
            return .stage
        case .earlyBird, .nightOwl, .perfectWeek:
            return .consistency
        case .levelUp, .planExplorer:
            return .plan
        case .marathon, .halfDayHero, .ironWill:
            return .duration
        }
    }

    enum Category: String, CaseIterable {
        case milestone
        case stage
        case consistency
        case plan
        case duration
    }
}
