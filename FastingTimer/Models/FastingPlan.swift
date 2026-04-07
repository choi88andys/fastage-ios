//
//  FastingPlan.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum FastingPlan: String, Codable, CaseIterable, Identifiable {
    case twelve12 = "12:12"
    case fourteen10 = "14:10"
    case sixteen8 = "16:8"
    case eighteen6 = "18:6"
    case twenty4 = "20:4"
    case omad = "23:1"

    var id: String { rawValue }

    var fastingHours: Int {
        switch self {
        case .twelve12:  return 12
        case .fourteen10: return 14
        case .sixteen8:  return 16
        case .eighteen6: return 18
        case .twenty4:   return 20
        case .omad:      return 23
        }
    }

    var eatingHours: Int {
        24 - fastingHours
    }

    var fastingDuration: TimeInterval {
        TimeInterval(fastingHours) * 3600
    }

    var eatingDuration: TimeInterval {
        TimeInterval(eatingHours) * 3600
    }

    var requiresPremium: Bool {
        switch self {
        case .twelve12, .fourteen10, .sixteen8:
            return false
        case .eighteen6, .twenty4, .omad:
            return true
        }
    }

    var displayName: String {
        rawValue
    }

    var localizedDescription: String {
        switch self {
        case .twelve12:
            return "fastingPlan1212Description".localized()
        case .fourteen10:
            return "fastingPlan1410Description".localized()
        case .sixteen8:
            return "fastingPlan168Description".localized()
        case .eighteen6:
            return "fastingPlan186Description".localized()
        case .twenty4:
            return "fastingPlan204Description".localized()
        case .omad:
            return "fastingPlanOMADDescription".localized()
        }
    }

    var difficultyLevel: String {
        switch self {
        case .twelve12:   return "difficultyBeginner".localized()
        case .fourteen10: return "difficultyEasy".localized()
        case .sixteen8:   return "difficultyModerate".localized()
        case .eighteen6:  return "difficultyIntermediate".localized()
        case .twenty4:    return "difficultyAdvanced".localized()
        case .omad:       return "difficultyExpert".localized()
        }
    }
}
