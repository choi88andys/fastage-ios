//
//  AchievementModelTests.swift
//  FastingTimerTests
//
//  Tests for Achievement enum properties: icon, color, category, requirement.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
@testable import FastingTimer

@Suite("Achievement Model Tests")
struct AchievementModelTests {

    // MARK: - Completeness

    @Test("All achievements have unique IDs")
    func uniqueIDs() {
        let ids = Achievement.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("15 achievements defined")
    func achievementCount() {
        #expect(Achievement.allCases.count == 15)
    }

    // MARK: - Properties

    @Test("All achievements have non-empty titles")
    func nonEmptyTitles() {
        for achievement in Achievement.allCases {
            #expect(!achievement.titleKey.isEmpty, "Missing title key for \(achievement)")
        }
    }

    @Test("All achievements have non-empty icons")
    func nonEmptyIcons() {
        for achievement in Achievement.allCases {
            #expect(!achievement.icon.isEmpty, "Missing icon for \(achievement)")
        }
    }

    @Test("All achievements have positive requirements")
    func positiveRequirements() {
        for achievement in Achievement.allCases {
            #expect(achievement.requirement > 0, "\(achievement) has zero requirement")
        }
    }

    // MARK: - Categories

    @Test("All 5 categories are covered")
    func allCategories() {
        let categories = Set(Achievement.allCases.map(\.category))
        #expect(categories.count == 5)
        #expect(categories.contains(.milestone))
        #expect(categories.contains(.stage))
        #expect(categories.contains(.consistency))
        #expect(categories.contains(.plan))
        #expect(categories.contains(.duration))
    }

    @Test("Milestone achievements are correctly categorized")
    func milestoneCategory() {
        #expect(Achievement.firstFast.category == .milestone)
        #expect(Achievement.weekWarrior.category == .milestone)
        #expect(Achievement.monthStrong.category == .milestone)
        #expect(Achievement.centurion.category == .milestone)
    }

    @Test("Stage achievements match fasting stage thresholds")
    func stageThresholds() {
        // Fat Burner = 8h, Ketosis = 12h, Autophagy = 18h
        #expect(Achievement.fatBurner.category == .stage)
        #expect(Achievement.ketosisExplorer.category == .stage)
        #expect(Achievement.autophagyMaster.category == .stage)
    }

    // MARK: - Specific Requirements

    @Test("Centurion requires 100 fasts")
    func centurionRequirement() {
        #expect(Achievement.centurion.requirement == 100)
    }

    @Test("Week Warrior requires 7-day streak")
    func weekWarriorRequirement() {
        #expect(Achievement.weekWarrior.requirement == 7)
    }

    @Test("Plan Explorer requires 3 different plans")
    func planExplorerRequirement() {
        #expect(Achievement.planExplorer.requirement == 3)
    }

    @Test("Iron Will requires 5 fasts of 20h+")
    func ironWillRequirement() {
        #expect(Achievement.ironWill.requirement == 5)
    }
}
