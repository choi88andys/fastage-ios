//
//  AchievementsViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("AchievementsViewModel Tests")
@MainActor
struct AchievementsViewModelTests {

    private let vm = AchievementsViewModel()

    // MARK: - Helpers

    private func makeRecord(
        daysAgo: Int,
        hour: Int = 8,
        isCompleted: Bool = true,
        plan: FastingPlan = .sixteen8,
        durationOverride: TimeInterval? = nil
    ) -> FastingRecord {
        var components = Calendar.current.dateComponents(
            [.year, .month, .day], from: Date()
        )
        components.day! -= daysAgo
        components.hour = hour
        let start = Calendar.current.date(from: components)!
        let duration = durationOverride ?? plan.fastingDuration
        let end = isCompleted ? start.addingTimeInterval(duration) : nil
        return FastingRecord(
            plan: plan,
            startDate: start,
            endDate: end,
            isCompleted: isCompleted
        )
    }

    // MARK: - Empty State

    @Test("No achievements with empty records")
    func emptyRecords() {
        let unlocked = vm.unlockedAchievements(from: [])
        #expect(unlocked.isEmpty)
    }

    @Test("All progress is 0 with empty records")
    func emptyProgress() {
        for achievement in Achievement.allCases {
            #expect(vm.progress(for: achievement, from: []) == 0)
        }
    }

    // MARK: - Milestone

    @Test("First Fast unlocks with 1 completed record")
    func firstFast() {
        let records = [makeRecord(daysAgo: 0)]
        #expect(vm.isUnlocked(.firstFast, from: records))
    }

    @Test("First Fast not unlocked with 0 completed records")
    func firstFastLocked() {
        let records = [makeRecord(daysAgo: 0, isCompleted: false)]
        #expect(!vm.isUnlocked(.firstFast, from: records))
    }

    @Test("Centurion requires 100 completed fasts")
    func centurion() {
        let records = (0..<99).map { makeRecord(daysAgo: $0) }
        #expect(!vm.isUnlocked(.centurion, from: records))

        let full = (0..<100).map { makeRecord(daysAgo: $0) }
        #expect(vm.isUnlocked(.centurion, from: full))
    }

    @Test("Centurion progress tracks count")
    func centurionProgress() {
        let records = (0..<50).map { makeRecord(daysAgo: $0) }
        let progress = vm.progress(for: .centurion, from: records)
        #expect(progress == 0.5)
    }

    // MARK: - Stage

    @Test("Fat Burner unlocks with 8h+ fast")
    func fatBurner() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 8 * 3600)]
        #expect(vm.isUnlocked(.fatBurner, from: records))
    }

    @Test("Fat Burner locked with short fast")
    func fatBurnerLocked() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 7 * 3600)]
        #expect(!vm.isUnlocked(.fatBurner, from: records))
    }

    @Test("Ketosis Explorer unlocks with 12h+ fast")
    func ketosisExplorer() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 12 * 3600)]
        #expect(vm.isUnlocked(.ketosisExplorer, from: records))
    }

    @Test("Autophagy Master unlocks with 18h+ fast")
    func autophagyMaster() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 18 * 3600)]
        #expect(vm.isUnlocked(.autophagyMaster, from: records))
    }

    // MARK: - Consistency

    @Test("Early Bird counts fasts before 8am")
    func earlyBird() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, hour: 6) }
        #expect(vm.isUnlocked(.earlyBird, from: records))
    }

    @Test("Early Bird not unlocked with late starts")
    func earlyBirdLocked() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, hour: 9) }
        #expect(!vm.isUnlocked(.earlyBird, from: records))
    }

    @Test("Night Owl counts fasts after 8pm")
    func nightOwl() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, hour: 21) }
        #expect(vm.isUnlocked(.nightOwl, from: records))
    }

    // MARK: - Plan

    @Test("Plan Explorer unlocks with 3+ different plans")
    func planExplorer() {
        let records = [
            makeRecord(daysAgo: 0, plan: .twelve12),
            makeRecord(daysAgo: 1, plan: .sixteen8),
            makeRecord(daysAgo: 2, plan: .eighteen6)
        ]
        #expect(vm.isUnlocked(.planExplorer, from: records))
    }

    @Test("Plan Explorer locked with 2 plans")
    func planExplorerLocked() {
        let records = [
            makeRecord(daysAgo: 0, plan: .twelve12),
            makeRecord(daysAgo: 1, plan: .sixteen8)
        ]
        #expect(!vm.isUnlocked(.planExplorer, from: records))
    }

    @Test("Level Up detects plan progression")
    func levelUp() {
        let records = [
            makeRecord(daysAgo: 5, plan: .twelve12),
            makeRecord(daysAgo: 0, plan: .sixteen8)
        ]
        #expect(vm.isUnlocked(.levelUp, from: records))
    }

    @Test("Level Up locked when staying on same plan")
    func levelUpLocked() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, plan: .sixteen8) }
        #expect(!vm.isUnlocked(.levelUp, from: records))
    }

    // MARK: - Duration

    @Test("Marathon unlocks with 24h+ fast")
    func marathon() {
        let records = [makeRecord(daysAgo: 0, durationOverride: 24 * 3600)]
        #expect(vm.isUnlocked(.marathon, from: records))
    }

    @Test("Half Day Hero requires 10+ fasts of 12h+")
    func halfDayHero() {
        let records = (0..<10).map { makeRecord(daysAgo: $0, durationOverride: 13 * 3600) }
        #expect(vm.isUnlocked(.halfDayHero, from: records))
    }

    @Test("Iron Will requires 5+ fasts of 20h+")
    func ironWill() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, durationOverride: 20 * 3600) }
        #expect(vm.isUnlocked(.ironWill, from: records))
    }

    @Test("Iron Will locked with 4 fasts of 20h+")
    func ironWillLocked() {
        let records = (0..<4).map { makeRecord(daysAgo: $0, durationOverride: 20 * 3600) }
        #expect(!vm.isUnlocked(.ironWill, from: records))
    }

    // MARK: - Recent Unlock

    @Test("Recent unlock returns highest unlocked achievement")
    func recentUnlock() {
        let records = (0..<5).map { makeRecord(daysAgo: $0, durationOverride: 18 * 3600) }
        let recent = vm.recentUnlock(from: records)
        #expect(recent != nil)
    }

    @Test("Recent unlock nil with empty records")
    func recentUnlockEmpty() {
        #expect(vm.recentUnlock(from: []) == nil)
    }
}
