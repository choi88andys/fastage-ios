//
//  Strings.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum Strings {
    // MARK: - Tab
    static let tabTimer = "tabTimer".localized()
    static let tabHistory = "tabHistory".localized()
    static let tabStatistics = "tabStatistics".localized()
    static let tabSettings = "tabSettings".localized()

    // MARK: - Timer
    static let startFasting = "startFasting".localized()
    static let stopFasting = "stopFasting".localized()
    static let fastingInProgress = "fastingInProgress".localized()
    static let eatingWindow = "eatingWindow".localized()
    static let fastingComplete = "fastingComplete".localized()
    static let elapsed = "elapsed".localized()
    static let remaining = "remaining".localized()
    static let goalReached = "goalReached".localized()

    // MARK: - Onboarding
    static let onboardingWelcomeTitle = "onboardingWelcomeTitle".localized()
    static let onboardingWelcomeBody = "onboardingWelcomeBody".localized()
    static let onboardingPlanTitle = "onboardingPlanTitle".localized()
    static let onboardingPlanBody = "onboardingPlanBody".localized()
    static let onboardingNotificationTitle = "onboardingNotificationTitle".localized()
    static let onboardingNotificationBody = "onboardingNotificationBody".localized()
    static let getStarted = "getStarted".localized()
    static let next = "next".localized()
    static let skip = "skip".localized()
    static let enableNotifications = "enableNotifications".localized()
    static let maybeLater = "maybeLater".localized()

    // MARK: - History
    static let history = "history".localized()
    static let noRecords = "noRecords".localized()
    static let completed = "completed".localized()
    static let incomplete = "incomplete".localized()

    // MARK: - Statistics
    static let statistics = "statistics".localized()
    static let currentStreak = "currentStreak".localized()
    static let longestStreak = "longestStreak".localized()
    static let totalFasts = "totalFasts".localized()
    static let averageDuration = "averageDuration".localized()
    static let thisWeek = "thisWeek".localized()
    static let thisMonth = "thisMonth".localized()
    static let premiumRequired = "premiumRequired".localized()

    // MARK: - Settings
    static let settings = "settings".localized()
    static let fastingPlan = "fastingPlan".localized()
    static let notifications = "notifications".localized()
    static let restorePurchases = "restorePurchases".localized()
    static let upgradeToPremium = "upgradeToPremium".localized()
    static let premium = "premium".localized()
    static let version = "version".localized()

    // MARK: - Paywall
    static let paywallTitle = "paywallTitle".localized()
    static let paywallSubtitle = "paywallSubtitle".localized()
    static let paywallFeature1 = "paywallFeature1".localized()
    static let paywallFeature2 = "paywallFeature2".localized()
    static let paywallFeature3 = "paywallFeature3".localized()
    static let paywallFeature4 = "paywallFeature4".localized()
    static let weekly = "weekly".localized()
    static let yearly = "yearly".localized()
    static let freeTrial = "freeTrial".localized()
    static let subscribe = "subscribe".localized()
    static let paywallFeature5 = "paywallFeature5".localized()
    static let paywallFeature6 = "paywallFeature6".localized()
    static let termsOfService = "termsOfService".localized()
    static let privacyPolicy = "privacyPolicy".localized()

    // MARK: - Notification
    static let fastingCompleteNotificationTitle = "fastingCompleteNotificationTitle".localized()
    static let fastingCompleteNotificationBody = "fastingCompleteNotificationBody".localized()

    // MARK: - General
    static let cancel = "cancel".localized()
    static let ok = "ok".localized()
    static let days = "days".localized()
    static let hours = "hours".localized()
    static let minutes = "minutes".localized()
    static let error = "error".localized()
    static let on = "on".localized()
    static let off = "off".localized()
    static let saveErrorTitle = "saveErrorTitle".localized()
    static let saveErrorMessage = "saveErrorMessage".localized()
    static let loading = "loading".localized()

    // MARK: - Fasting Plan Descriptions
    static let fastingPlan1212Description = "fastingPlan1212Description".localized()
    static let fastingPlan1410Description = "fastingPlan1410Description".localized()
    static let fastingPlan168Description = "fastingPlan168Description".localized()
    static let fastingPlan186Description = "fastingPlan186Description".localized()
    static let fastingPlan204Description = "fastingPlan204Description".localized()
    static let fastingPlanOMADDescription = "fastingPlanOMADDescription".localized()

    // MARK: - Difficulty Levels
    static let difficultyBeginner = "difficultyBeginner".localized()
    static let difficultyEasy = "difficultyEasy".localized()
    static let difficultyModerate = "difficultyModerate".localized()
    static let difficultyIntermediate = "difficultyIntermediate".localized()
    static let difficultyAdvanced = "difficultyAdvanced".localized()
    static let difficultyExpert = "difficultyExpert".localized()

    // MARK: - Fasting Stages
    static let stageFed = "stageFed".localized()
    static let stageEarlyFasting = "stageEarlyFasting".localized()
    static let stageFatBurning = "stageFatBurning".localized()
    static let stageKetosis = "stageKetosis".localized()
    static let stageDeepKetosis = "stageDeepKetosis".localized()
    static let stageAutophagy = "stageAutophagy".localized()
    static let stageDeepAutophagy = "stageDeepAutophagy".localized()

    // MARK: - HealthKit
    static let healthInsights = "healthInsights".localized()
    static let healthKitPrompt = "healthKitPrompt".localized()
    static let connectHealthKit = "connectHealthKit".localized()
    static let noWeightData = "noWeightData".localized()
    static let currentWeight = "currentWeight".localized()
    static let monthlyChange = "monthlyChange".localized()

    // MARK: - Disclaimer
    static let healthDisclaimer = "healthDisclaimer".localized()

    // MARK: - Privacy
    static let privacyTitle = "privacyTitle".localized()
    static let privacyNoAccount = "privacyNoAccount".localized()
    static let privacyNoTracking = "privacyNoTracking".localized()
    static let privacyLocalData = "privacyLocalData".localized()
    static let privacyNoAds = "privacyNoAds".localized()
    static let privacyTagline = "privacyTagline".localized()

    // MARK: - Alert
    static let stopFastingAlertTitle = "stopFastingAlertTitle".localized()
    static let stopFastingAlertMessage = "stopFastingAlertMessage".localized()
    static let confirm = "confirm".localized()
    static let completeFasting = "completeFasting".localized()
    static let tapToReturnToday = "tapToReturnToday".localized()
    static let showAll = "showAll".localized()

    // MARK: - Glucose / CGM Pro
    static let glucoseTitle = "glucoseTitle".localized()
    static let connectDexcom = "connectDexcom".localized()
    static let disconnectDexcom = "disconnectDexcom".localized()
    static let dexcomConnected = "dexcomConnected".localized()
    static let dexcomNotConnected = "dexcomNotConnected".localized()
    static let currentGlucose = "currentGlucose".localized()
    static let glucoseStats = "glucoseStats".localized()
    static let averageGlucose = "averageGlucose".localized()
    static let timeInRange = "timeInRange".localized()
    static let glucoseVariability = "glucoseVariability".localized()
    static let fastingAverage = "fastingAverage".localized()
    static let eatingAverage = "eatingAverage".localized()
    static let mealScore = "mealScore".localized()
    static let weeklyInsights = "weeklyInsights".localized()
    static let stageVerified = "stageVerified".localized()
    static let stageUnverified = "stageUnverified".localized()
    static let noGlucoseData = "noGlucoseData".localized()
    static let monthly = "monthly".localized()
    static let dexcomSection = "dexcomSection".localized()
    static let glucoseTrend = "glucoseTrend".localized()
    static let sevenDays = "sevenDays".localized()
    static let fourteenDays = "fourteenDays".localized()
    static let thirtyDays = "thirtyDays".localized()
    static let improving = "improving".localized()
    static let stable = "stable".localized()
    static let declining = "declining".localized()
    static let glucoseUnit = "glucoseUnit".localized()
    static let minutesAgo = "minutesAgo".localized()

    // MARK: - Unified Glucose Chart
    static let cgmSource = "cgmSource".localized()
    static let manualEntry = "manualEntry".localized()

    // MARK: - Manual Glucose Logging
    static let addGlucose = "addGlucose".localized()
    static let addMeal = "addMeal".localized()
    static let addExercise = "addExercise".localized()
    static let save = "save".localized()
    static let glucoseContextTitle = "glucoseContextTitle".localized()
    static let glucoseEntryTime = "glucoseEntryTime".localized()
    static let glucoseEntryNote = "glucoseEntryNote".localized()
    static let glucoseEntryNotePlaceholder = "glucoseEntryNotePlaceholder".localized()
    static let mealType = "mealType".localized()
    static let mealCarbs = "mealCarbs".localized()
    static let mealCarbsHint = "mealCarbsHint".localized()
    static let mealNotePlaceholder = "mealNotePlaceholder".localized()
    static let exerciseType = "exerciseType".localized()
    static let exerciseIntensity = "exerciseIntensity".localized()
    static let exerciseDuration = "exerciseDuration".localized()
    static let recentActivity = "recentActivity".localized()

    // MARK: - Accessibility
    static let accessibilityPreviousMonth = "accessibilityPreviousMonth".localized()
    static let accessibilityNextMonth = "accessibilityNextMonth".localized()
    static let accessibilityFastingCompleted = "accessibilityFastingCompleted".localized()
    static let accessibilityFastingIncomplete = "accessibilityFastingIncomplete".localized()
    static let accessibilityPremiumRequired = "accessibilityPremiumRequired".localized()
    static let accessibilitySelectPlan = "accessibilitySelectPlan".localized()
    static let accessibilityCurrentPlan = "accessibilityCurrentPlan".localized()
    static let accessibilityGlucoseValue = "accessibilityGlucoseValue".localized()
    static let accessibilityStatPeriod = "accessibilityStatPeriod".localized()
    static let accessibilityActiveDays = "accessibilityActiveDays".localized()
    static let accessibilityTotalSessions = "accessibilityTotalSessions".localized()
    static let accessibilityWeightChart = "accessibilityWeightChart".localized()

    // MARK: - Insights
    static let personalInsights = "personalInsights".localized()
    static let insightsEmptyTitle = "insightsEmptyTitle".localized()
    static let insightsEmptyBody = "insightsEmptyBody".localized()

    // MARK: - Achievements
    static let achievements = "achievements".localized()
    static let achievementsEmptyTitle = "achievementsEmptyTitle".localized()
    static let achievementsEmptyBody = "achievementsEmptyBody".localized()
    static let unlockGlucose = "unlockGlucose".localized()
    static let unlockGlucoseBody = "unlockGlucoseBody".localized()

    // MARK: - HealthKit Glucose
    static let glucoseFromHealthKit = "glucoseFromHealthKit".localized()
    static let glucoseSource = "glucoseSource".localized()
    static let glucoseFromHealthKitNote = "glucoseFromHealthKitNote".localized()

    // MARK: - General (Supplementary)
    static let range = "range".localized()
}
