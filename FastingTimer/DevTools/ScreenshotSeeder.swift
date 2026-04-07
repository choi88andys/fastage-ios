//
//  ScreenshotSeeder.swift
//  FastingTimer
//
//  Deterministic data seeder for App Store screenshots.
//  Each scenario produces identical results on every run.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

#if DEV_MODE
import SwiftData
import SwiftUI

@MainActor
enum ScreenshotSeeder {

    enum Scenario: String, CaseIterable {
        case timerKetosis       // #1: Active timer at Ketosis stage
        case glucoseChart       // #2: Timer with glucose badge + unified chart
        case achievements       // #3: Achievements grid (8/15 unlocked)
        case historyCalendar    // #4: Calendar history with rich data
        case planSelection      // #5: 6 fasting plans visible
        case healthDashboard    // #6: Weight + glucose dashboard
        case insightsCarousel   // #7: Personal insights cards
        case statisticsOverview // #8: Stats grid + weekly chart
        case glucoseLogging     // #9: Quick health logging dashboard
    }

    struct Config {
        let targetTab: Int
        let scrollAnchorID: String?
    }

    // MARK: - Public API

    static func seed(
        _ scenario: Scenario,
        context: ModelContext,
        healthKitService: HealthKitService
    ) {
        DevConfiguration.shared.clearAllData(in: context)

        switch scenario {
        case .timerKetosis:       seedTimerKetosis(context: context)
        case .glucoseChart:       seedGlucoseChart(context: context, healthKit: healthKitService)
        case .achievements:       seedAchievements(context: context)
        case .historyCalendar:    seedHistoryCalendar(context: context)
        case .planSelection:      seedPlanSelection()
        case .healthDashboard:    seedHealthDashboard(context: context, healthKit: healthKitService)
        case .insightsCarousel:   seedInsightsCarousel(context: context)
        case .statisticsOverview: seedStatisticsOverview(context: context)
        case .glucoseLogging:     seedGlucoseLogging(context: context)
        }
    }

    static func config(for scenario: Scenario) -> Config {
        switch scenario {
        case .timerKetosis:       Config(targetTab: 0, scrollAnchorID: nil)
        case .glucoseChart:       Config(targetTab: 0, scrollAnchorID: nil)
        case .achievements:       Config(targetTab: 2, scrollAnchorID: "achievements")
        case .historyCalendar:    Config(targetTab: 1, scrollAnchorID: nil)
        case .planSelection:      Config(targetTab: 0, scrollAnchorID: nil)
        case .healthDashboard:    Config(targetTab: 2, scrollAnchorID: "healthInsights")
        case .insightsCarousel:   Config(targetTab: 0, scrollAnchorID: nil)
        case .statisticsOverview: Config(targetTab: 2, scrollAnchorID: nil)
        case .glucoseLogging:     Config(targetTab: 2, scrollAnchorID: "glucoseLog")
        }
    }

    // MARK: - Scenario: #1 Timer at Ketosis

    private static func seedTimerKetosis(context: ModelContext) {
        // 12h elapsed on 16:8 → Ketosis stage (12-14h), progress ≈ 75%
        let startDate = Date().addingTimeInterval(-12 * 3600)
        let state = FastingState(
            isActive: true,
            planRawValue: FastingPlan.sixteen8.rawValue,
            startDate: startDate,
            targetDuration: FastingPlan.sixteen8.fastingDuration
        )
        state.save()
        UserDefaults.standard.set(FastingPlan.sixteen8.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)

        DevConfiguration.shared.premiumOverride = true
        DevConfiguration.shared.fastingTimeOffset = 0

        // Single glucose entry for badge display
        let glucose = GlucoseEntry(
            value: 92,
            date: Date().addingTimeInterval(-5 * 60),
            context: .fasting
        )
        context.insert(glucose)

        // Active fasting record
        let record = FastingRecord(
            plan: .sixteen8,
            startDate: startDate
        )
        context.insert(record)

        try? context.save()
    }

    // MARK: - Scenario: #2 Glucose Chart

    private static func seedGlucoseChart(context: ModelContext, healthKit: HealthKitService) {
        // 16h elapsed on 18:6 → Deep Ketosis (14-18h), progress ≈ 89%
        let startDate = Date().addingTimeInterval(-16 * 3600)
        let state = FastingState(
            isActive: true,
            planRawValue: FastingPlan.eighteen6.rawValue,
            startDate: startDate,
            targetDuration: FastingPlan.eighteen6.fastingDuration
        )
        state.save()
        UserDefaults.standard.set(FastingPlan.eighteen6.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)

        DevConfiguration.shared.premiumOverride = true
        DevConfiguration.shared.fastingTimeOffset = 0

        // CGM readings: realistic 24h pattern
        DevConfiguration.shared.populateMockHealthKitGlucose(into: healthKit, days: 1)

        // Manual glucose entries at meal times (diamond markers on chart)
        let meals: [(Double, GlucoseContext, Double)] = [
            (-20 * 3600, .postMeal, 142),  // dinner last night
            (-14 * 3600, .beforeSleep, 98), // before sleep
            (-5 * 60, .fasting, 82),        // latest reading
        ]
        for (offset, ctx, value) in meals {
            let entry = GlucoseEntry(
                value: value,
                date: Date().addingTimeInterval(offset),
                context: ctx
            )
            context.insert(entry)
        }

        // Active fasting record
        let record = FastingRecord(plan: .eighteen6, startDate: startDate)
        context.insert(record)

        try? context.save()
    }

    // MARK: - Scenario: #3 Achievements (8/15 unlocked)

    private static func seedAchievements(context: ModelContext) {
        // Not fasting
        FastingState.empty.save()
        DevConfiguration.shared.premiumOverride = false
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var records: [FastingRecord] = []

        // 7-day streak (weekWarrior) + earlyBird (5 morning fasts)
        for dayOffset in 0..<10 {
            let start = cal.date(byAdding: .day, value: -dayOffset, to: today)!
                .addingTimeInterval(6 * 3600) // 6 AM start
            let plan: FastingPlan = dayOffset % 3 == 0 ? .eighteen6 : .sixteen8
            let duration = plan.fastingDuration + 1800 // slightly over target
            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: true
            )
            records.append(record)
        }

        // nightOwl records (5 evening fasts, older dates)
        for i in 0..<5 {
            let start = cal.date(byAdding: .day, value: -(15 + i), to: today)!
                .addingTimeInterval(20 * 3600) // 8 PM start
            let record = FastingRecord(
                plan: .sixteen8,
                startDate: start,
                endDate: start.addingTimeInterval(16 * 3600 + 900),
                isCompleted: true
            )
            records.append(record)
        }

        // Additional records for halfDayHero (10× 12h+) and planExplorer (3 plans)
        let extraPlans: [FastingPlan] = [.fourteen10, .twelve12, .fourteen10, .twelve12,
                                          .sixteen8, .sixteen8, .eighteen6, .fourteen10,
                                          .sixteen8, .sixteen8]
        for (i, plan) in extraPlans.enumerated() {
            let start = cal.date(byAdding: .day, value: -(25 + i), to: today)!
                .addingTimeInterval(7 * 3600)
            let duration = max(plan.fastingDuration, 12 * 3600) + 600
            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: true
            )
            records.append(record)
        }

        // A few incomplete records for realism
        for i in 0..<3 {
            let start = cal.date(byAdding: .day, value: -(40 + i), to: today)!
                .addingTimeInterval(19 * 3600)
            let record = FastingRecord(
                plan: .sixteen8,
                startDate: start,
                endDate: start.addingTimeInterval(8 * 3600),
                isCompleted: false
            )
            records.append(record)
        }

        for record in records { context.insert(record) }
        try? context.save()
    }

    // MARK: - Scenario: #4 Calendar History

    private static func seedHistoryCalendar(context: ModelContext) {
        FastingState.empty.save()
        DevConfiguration.shared.premiumOverride = false
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        // Use previous month (always complete) so calendar looks full regardless of today's date
        let previousMonth = cal.date(byAdding: .month, value: -1, to: today)!
        let daysInPrevMonth = cal.range(of: .day, in: .month, for: previousMonth)!.count
        let planCycle: [FastingPlan] = [.sixteen8, .sixteen8, .sixteen8, .eighteen6, .fourteen10]
        let skipDays: Set<Int> = [3, 8, 14, 19, 25, 29] // Days without records

        for day in 1...daysInPrevMonth {
            if skipDays.contains(day) { continue }

            var components = cal.dateComponents([.year, .month], from: previousMonth)
            components.day = day
            let plan = planCycle[(day - 1) % planCycle.count]
            let startHour = day % 2 == 0 ? 6 : 19 // alternate AM/PM
            components.hour = startHour

            guard let start = cal.date(from: components) else { continue }
            let completed = day % 5 != 0 // 80% completion
            let duration = completed
                ? plan.fastingDuration + Double(day * 120) // slight variation
                : plan.fastingDuration * 0.6

            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: completed
            )
            context.insert(record)
        }

        // Also add today's record so current month isn't empty
        let todayRecord = FastingRecord(
            plan: .sixteen8,
            startDate: today.addingTimeInterval(7 * 3600),
            endDate: today.addingTimeInterval(23 * 3600),
            isCompleted: true
        )
        context.insert(todayRecord)

        try? context.save()
    }

    // MARK: - Scenario: #5 Plan Selection

    private static func seedPlanSelection() {
        // Not fasting, plan selector prominent
        FastingState.empty.save()
        UserDefaults.standard.set(FastingPlan.sixteen8.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)
        DevConfiguration.shared.premiumOverride = true // all plans unlocked
        DevConfiguration.shared.fastingTimeOffset = 0
    }

    // MARK: - Scenario: #6 Health Dashboard

    private static func seedHealthDashboard(context: ModelContext, healthKit: HealthKitService) {
        FastingState.empty.save()
        DevConfiguration.shared.premiumOverride = true
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        // Weight: 14 entries over 30 days, 78.5 → 75.2 kg downward trend
        var weightEntries: [HealthKitService.WeightEntry] = []
        for i in 0..<14 {
            let daysAgo = 30 - (i * 2) // every ~2 days
            let date = cal.date(byAdding: .day, value: -daysAgo, to: today)!
                .addingTimeInterval(8 * 3600)
            let weight = 78.5 - (Double(i) * 0.236) // linear decline ~3.3kg
            weightEntries.append(HealthKitService.WeightEntry(date: date, weightKg: weight))
        }
        healthKit.weightEntries = weightEntries
        healthKit.latestWeight = weightEntries.last?.weightKg
        healthKit.isAuthorized = true

        // CGM glucose: 7 days
        DevConfiguration.shared.populateMockHealthKitGlucose(into: healthKit, days: 7)

        // Manual glucose entries: 3-4 per day for 7 days
        for day in 0..<7 {
            let base = cal.date(byAdding: .day, value: -day, to: today)!
            let entries: [(Double, GlucoseContext, Double)] = [
                (7 * 3600, .fasting, 82 + Double(day)),
                (12.5 * 3600, .postMeal, 125 - Double(day * 2)),
                (18 * 3600, .postMeal, 118 + Double(day)),
                (22 * 3600, .beforeSleep, 95 - Double(day)),
            ]
            for (offset, ctx, value) in entries {
                let entry = GlucoseEntry(
                    value: value,
                    date: base.addingTimeInterval(offset),
                    context: ctx
                )
                context.insert(entry)
            }
        }

        // Fasting records for split computation
        seedStandardRecords(count: 25, context: context)

        try? context.save()
    }

    // MARK: - Scenario: #7 Personal Insights

    private static func seedInsightsCarousel(context: ModelContext) {
        FastingState.empty.save()
        UserDefaults.standard.set(FastingPlan.sixteen8.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)
        DevConfiguration.shared.premiumOverride = false
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        // 25 records over 3 weeks — triggers all insight types
        let planCycle: [FastingPlan] = [.sixteen8, .sixteen8, .sixteen8, .eighteen6, .fourteen10]
        for i in 0..<25 {
            let daysAgo = 21 - i
            guard daysAgo >= 0 else { continue }
            let dayOfWeek = cal.component(.weekday, from: cal.date(byAdding: .day, value: -daysAgo, to: today)!)
            let start = cal.date(byAdding: .day, value: -daysAgo, to: today)!
                .addingTimeInterval(dayOfWeek == 4 ? 6 * 3600 : 19 * 3600) // Wed = morning, rest = evening
            let plan = planCycle[i % planCycle.count]
            let completed = i % 6 != 0 // ~84% completion
            let duration = completed
                ? plan.fastingDuration + Double(i * 300)
                : plan.fastingDuration * 0.5

            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: completed
            )
            context.insert(record)
        }

        try? context.save()
    }

    // MARK: - Scenario: #8 Statistics Overview

    private static func seedStatisticsOverview(context: ModelContext) {
        FastingState.empty.save()
        DevConfiguration.shared.premiumOverride = false
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        // 14-day streak (current)
        for i in 0..<14 {
            let start = cal.date(byAdding: .day, value: -i, to: today)!
                .addingTimeInterval(19 * 3600)
            let record = FastingRecord(
                plan: .sixteen8,
                startDate: start,
                endDate: start.addingTimeInterval(16 * 3600 + Double(i * 600)),
                isCompleted: true
            )
            context.insert(record)
        }

        // Older records (31 more, some incomplete)
        for i in 14..<45 {
            let start = cal.date(byAdding: .day, value: -i, to: today)!
                .addingTimeInterval(i % 2 == 0 ? 7 * 3600 : 20 * 3600)
            let plan: FastingPlan = i % 4 == 0 ? .eighteen6 : .sixteen8
            let completed = i % 7 != 0
            let duration = completed
                ? plan.fastingDuration + Double((i % 10) * 600)
                : plan.fastingDuration * 0.55

            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: completed
            )
            context.insert(record)
        }

        // Specific this-week data for bar chart: [16, 0, 18, 16, 0, 20, 16]
        // Already covered by the 14-day streak above — the most recent 7 days will
        // produce bars. Skip-days are not in the streak, so we need to adjust.
        // The streak seeds all 14 days — to get 0-bars on Tue/Fri, we'd need to
        // skip those days. But the streak wouldn't be 14 then.
        // For visual impact, a full 14-day streak with all-green bars is better.

        try? context.save()
    }

    // MARK: - Scenario: #9 Glucose Logging

    private static func seedGlucoseLogging(context: ModelContext) {
        FastingState.empty.save()
        DevConfiguration.shared.premiumOverride = true
        DevConfiguration.shared.fastingTimeOffset = 0

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        // Glucose entries: 6 over 3 days
        let glucoseData: [(Int, Double, Double, GlucoseContext)] = [
            (0, 7, 88, .fasting),
            (0, 12.5, 132, .postMeal),
            (-1, 7, 85, .fasting),
            (-1, 13, 141, .postMeal),
            (-2, 7, 90, .fasting),
            (-2, 18.5, 119, .postMeal),
        ]
        for (dayOffset, hour, value, ctx) in glucoseData {
            let date = cal.date(byAdding: .day, value: dayOffset, to: today)!
                .addingTimeInterval(hour * 3600)
            let entry = GlucoseEntry(value: value, date: date, context: ctx)
            context.insert(entry)
        }

        // Meal logs: 4 recent
        let meals: [(Int, Double, MealType, Double?, String)] = [
            (0, 12, .lunch, 45, "Salad bowl"),
            (-1, 7.5, .breakfast, 30, "Oatmeal"),
            (-1, 12.5, .lunch, 55, "Bibimbap"),
            (-1, 19, .dinner, 40, "Grilled chicken"),
        ]
        for (dayOffset, hour, mealType, carbs, note) in meals {
            let date = cal.date(byAdding: .day, value: dayOffset, to: today)!
                .addingTimeInterval(hour * 3600)
            let meal = MealLog(date: date, mealType: mealType, carbsGrams: carbs, note: note)
            context.insert(meal)
        }

        // Exercise logs: 2 recent
        let exercises: [(Int, Double, ExerciseType, ExerciseIntensity, Double)] = [
            (0, 7, .running, .moderate, 30),
            (-1, 18, .yoga, .light, 45),
        ]
        for (dayOffset, hour, exerciseType, intensity, duration) in exercises {
            let date = cal.date(byAdding: .day, value: dayOffset, to: today)!
                .addingTimeInterval(hour * 3600)
            let exercise = ExerciseLog(
                date: date,
                exerciseType: exerciseType,
                intensity: intensity,
                durationMinutes: duration
            )
            context.insert(exercise)
        }

        try? context.save()
    }

    // MARK: - Helpers

    /// Insert standard fasting records for scenarios needing background data.
    private static func seedStandardRecords(count: Int, context: ModelContext) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let plans: [FastingPlan] = [.sixteen8, .sixteen8, .eighteen6, .fourteen10, .sixteen8]

        for i in 0..<count {
            let plan = plans[i % plans.count]
            let start = cal.date(byAdding: .day, value: -i, to: today)!
                .addingTimeInterval(i % 2 == 0 ? 7 * 3600 : 19 * 3600)
            let completed = i % 5 != 0
            let duration = completed
                ? plan.fastingDuration + Double(i * 300)
                : plan.fastingDuration * 0.6

            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: completed
            )
            context.insert(record)
        }
    }
}
#endif
