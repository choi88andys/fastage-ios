//
//  DevConfiguration.swift
//  FastingTimer
//
//  Debug-only configuration for testing features without waiting hours.
//  Compiled out of Release builds via #if DEV_MODE.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

#if DEV_MODE
import SwiftUI
import SwiftData

@MainActor
@Observable
final class DevConfiguration {
    static let shared = DevConfiguration()

    /// Override premium status for testing paywall/premium features.
    var premiumOverride: Bool? = nil

    /// Time offset in seconds added to fasting elapsed time.
    /// e.g., 14 * 3600 = pretend current fast started 14 hours ago.
    var fastingTimeOffset: TimeInterval = 0

    /// Convenience: formatted offset for display.
    var fastingTimeOffsetHours: Double {
        get { fastingTimeOffset / 3600 }
        set { fastingTimeOffset = newValue * 3600 }
    }

    // MARK: - Mock Data Generation

    /// Generate mock fasting records spanning the last N days.
    func generateMockFastingRecords(count: Int, in context: ModelContext) {
        let plans: [FastingPlan] = [.twelve12, .fourteen10, .sixteen8, .eighteen6, .twenty4]

        for i in 0..<count {
            let plan = plans[i % plans.count]
            let daysAgo = count - 1 - i
            var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            components.day! -= daysAgo
            components.hour = [6, 7, 8, 19, 20, 21].randomElement()!
            let start = Calendar.current.date(from: components)!
            let completed = Double.random(in: 0...1) > 0.2 // 80% completion
            let duration = completed
                ? plan.fastingDuration + Double.random(in: -1800...3600)
                : plan.fastingDuration * Double.random(in: 0.3...0.8)

            let record = FastingRecord(
                plan: plan,
                startDate: start,
                endDate: start.addingTimeInterval(duration),
                isCompleted: completed
            )
            context.insert(record)
        }

        do { try context.save() } catch { print("[DevTools] Save failed: \(error)") }
    }

    /// Generate mock glucose entries spanning the last N days through today.
    func generateMockGlucoseEntries(days: Int, in context: ModelContext) {
        let contexts: [GlucoseContext] = [.fasting, .preMeal, .postMeal, .beforeSleep]

        for day in 0..<days {
            let readingsPerDay = Int.random(in: 3...6)
            for reading in 0..<readingsPerDay {
                let hoursIntoDay = Double(reading) * (24.0 / Double(readingsPerDay))
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.day! -= (days - 1 - day)
                let baseDate = Calendar.current.date(from: components)!
                let date = baseDate.addingTimeInterval(hoursIntoDay * 3600)

                let glucoseContext = contexts[reading % contexts.count]
                let baseValue: Double = switch glucoseContext {
                case .fasting: Double.random(in: 75...95)
                case .preMeal: Double.random(in: 80...100)
                case .postMeal: Double.random(in: 110...160)
                case .beforeSleep: Double.random(in: 85...110)
                case .other: Double.random(in: 80...120)
                }

                let entry = GlucoseEntry(
                    value: baseValue,
                    date: date,
                    context: glucoseContext
                )
                context.insert(entry)
            }
        }

        do { try context.save() } catch { print("[DevTools] Save failed: \(error)") }
    }

    /// Generate mock HealthKit-style glucose data into the service.
    func populateMockHealthKitGlucose(into service: HealthKitService, days: Int) {
        var entries: [HealthKitService.GlucoseHealthKitEntry] = []

        for day in 0..<days {
            let readingsPerDay = Int.random(in: 20...48) // CGM reads every 5-15 min
            for reading in 0..<readingsPerDay {
                let hoursIntoDay = Double(reading) * (24.0 / Double(readingsPerDay))
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.day! -= (days - 1 - day)
                let baseDate = Calendar.current.date(from: components)!
                let date = baseDate.addingTimeInterval(hoursIntoDay * 3600)

                // Simulate realistic CGM pattern
                let hourOfDay = Int(hoursIntoDay) % 24
                let baseValue: Double = switch hourOfDay {
                case 0...5: Double.random(in: 72...88)   // overnight
                case 6...8: Double.random(in: 85...100)  // dawn phenomenon
                case 9...10: Double.random(in: 110...145) // post-breakfast
                case 11...12: Double.random(in: 90...110) // recovery
                case 13...14: Double.random(in: 115...150) // post-lunch
                case 15...17: Double.random(in: 85...105) // afternoon
                case 18...20: Double.random(in: 110...155) // post-dinner
                default: Double.random(in: 80...100)      // evening
                }

                entries.append(HealthKitService.GlucoseHealthKitEntry(
                    date: date,
                    valueMgDL: baseValue,
                    source: "Dexcom G7 (Mock)"
                ))
            }
        }

        service.glucoseEntries = entries.sorted { $0.date < $1.date }
    }

    /// Clear all SwiftData records.
    func clearAllData(in context: ModelContext) {
        try? context.delete(model: FastingRecord.self)
        try? context.delete(model: GlucoseEntry.self)
        try? context.delete(model: MealLog.self)
        try? context.delete(model: ExerciseLog.self)
        try? context.delete(model: MealResponseScore.self)
        do { try context.save() } catch { print("[DevTools] Save failed: \(error)") }
    }
}
#endif
