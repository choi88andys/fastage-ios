//
//  AchievementsViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class AchievementsViewModel {

    /// Returns the set of achievements unlocked by the given records.
    func unlockedAchievements(from records: [FastingRecord]) -> Set<Achievement> {
        var unlocked = Set<Achievement>()
        for achievement in Achievement.allCases {
            if isUnlocked(achievement, from: records) {
                unlocked.insert(achievement)
            }
        }
        return unlocked
    }

    /// Progress toward unlocking (0.0–1.0).
    func progress(for achievement: Achievement, from records: [FastingRecord]) -> Double {
        let current = currentValue(for: achievement, from: records)
        let requirement = Double(achievement.requirement)
        guard requirement > 0 else { return 0 }
        return min(Double(current) / requirement, 1.0)
    }

    /// Most recently unlocked achievement (by record date).
    func recentUnlock(from records: [FastingRecord]) -> Achievement? {
        let unlocked = unlockedAchievements(from: records)
        // Return the hardest-to-earn unlocked achievement as "recent"
        return Achievement.allCases.last { unlocked.contains($0) }
    }

    // MARK: - Unlock Checks

    func isUnlocked(_ achievement: Achievement, from records: [FastingRecord]) -> Bool {
        currentValue(for: achievement, from: records) >= achievement.requirement
    }

    func currentValue(for achievement: Achievement, from records: [FastingRecord]) -> Int {
        let completed = records.filter { $0.isCompleted }

        switch achievement {
        case .firstFast:
            return completed.count >= 1 ? 1 : 0

        case .weekWarrior:
            return currentStreak(from: completed)

        case .monthStrong:
            return currentStreak(from: completed)

        case .centurion:
            return completed.count

        case .fatBurner:
            // Reached fat burning stage (8h+)
            return completed.filter { $0.actualDuration >= 8 * 3600 }.isEmpty ? 0 : 1

        case .ketosisExplorer:
            // Reached ketosis (12h+)
            return completed.filter { $0.actualDuration >= 12 * 3600 }.isEmpty ? 0 : 1

        case .autophagyMaster:
            // Reached autophagy (18h+)
            return completed.filter { $0.actualDuration >= 18 * 3600 }.isEmpty ? 0 : 1

        case .earlyBird:
            let calendar = Calendar.current
            return completed.filter {
                calendar.component(.hour, from: $0.startDate) < 8
            }.count

        case .nightOwl:
            let calendar = Calendar.current
            return completed.filter {
                calendar.component(.hour, from: $0.startDate) >= 20
            }.count

        case .perfectWeek:
            return longestStreak(from: completed)

        case .levelUp:
            return hasLeveledUp(from: completed) ? 1 : 0

        case .planExplorer:
            return Set(completed.map(\.planRawValue)).count

        case .marathon:
            // 24h+ fast
            return completed.filter { $0.actualDuration >= 24 * 3600 }.isEmpty ? 0 : 1

        case .halfDayHero:
            // 12h+ fasts count
            return completed.filter { $0.actualDuration >= 12 * 3600 }.count

        case .ironWill:
            // 20h+ fasts count
            return completed.filter { $0.actualDuration >= 20 * 3600 }.count
        }
    }

    // MARK: - Helpers

    private func currentStreak(from completed: [FastingRecord]) -> Int {
        let dates = completed
            .map { $0.startDate.startOfDay }
        let uniqueDates = Array(Set(dates)).sorted(by: >)

        guard !uniqueDates.isEmpty else { return 0 }

        var streak = 0
        var expectedDate = Date().startOfDay

        for date in uniqueDates {
            if date == expectedDate
                || date == Calendar.current.date(byAdding: .day, value: -1, to: expectedDate) {
                streak += 1
                expectedDate = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
            } else {
                break
            }
        }
        return streak
    }

    private func longestStreak(from completed: [FastingRecord]) -> Int {
        let dates = completed.map { $0.startDate.startOfDay }
        let uniqueDates = Array(Set(dates)).sorted()
        guard !uniqueDates.isEmpty else { return 0 }

        var longest = 1
        var current = 1

        for i in 1..<uniqueDates.count {
            let daysBetween = uniqueDates[i].daysFrom(uniqueDates[i - 1])
            if daysBetween == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        return longest
    }

    /// Detects if user moved from a shorter to longer plan over time.
    private func hasLeveledUp(from completed: [FastingRecord]) -> Bool {
        guard completed.count >= 2 else { return false }

        let sorted = completed.sorted { $0.startDate < $1.startDate }
        guard let firstPlan = sorted.first?.plan,
              let lastPlan = sorted.last?.plan else { return false }

        return lastPlan.fastingHours > firstPlan.fastingHours
    }
}
