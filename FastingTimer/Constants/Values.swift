//
//  Values.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum Values {
    static let timerUpdateInterval: TimeInterval = 1.0
    static let animationDuration: Double = 0.3
    static let longAnimationDuration: Double = 0.6
    static let circularProgressLineWidth: CGFloat = 12
    static let circularProgressSize: CGFloat = 280
    static let onboardingPageCount: Int = 3
    static let maxStreakDisplayDays: Int = 365
    static let notificationLeadTimeSeconds: TimeInterval = 0
    static let weeklyPriceKRW: Int = 6_500
    static let yearlyPriceKRW: Int = 39_000
    static let freeTrialDays: Int = 3
    static let healthKitWeightDays: Int = 30
    static let liveActivityUpdateInterval: TimeInterval = 60

    // MARK: - Glucose

    static let glucoseNormalMin: Double = 70
    static let glucoseNormalMax: Double = 100
    static let glucoseElevatedMax: Double = 140
    static let glucoseRefreshInterval: TimeInterval = 300
    static let mealResponseWindowHours: Double = 2.0
    /// Glucose entries within this window after a MealLog are classified as eating.
    static let mealProximityWindow: TimeInterval = 2.0 * 3600
    static let glucoseTimeInRangeMin: Double = 70
    static let glucoseTimeInRangeMax: Double = 140
    static let glucoseStaleThresholdMinutes: Double = 15

}
