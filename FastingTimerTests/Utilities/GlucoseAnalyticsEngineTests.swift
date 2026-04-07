//
//  GlucoseAnalyticsEngineTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("GlucoseAnalyticsEngine Tests")
struct GlucoseAnalyticsEngineTests {

    private func makeReading(value: Double, minutesAgo: Double = 0) -> GlucoseReading {
        let date = Date().addingTimeInterval(-minutesAgo * 60)
        return GlucoseReading(
            recordId: UUID().uuidString, systemTime: date, displayTime: date,
            value: value, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
        )
    }

    // MARK: - Stats

    @Test("Empty readings returns zero stats")
    func emptyStats() {
        let stats = GlucoseAnalyticsEngine.computeStats(readings: [])
        #expect(stats.readingCount == 0)
        #expect(stats.averageGlucose == 0)
        #expect(stats.timeInRange == 0)
    }

    @Test("Average glucose calculation")
    func averageGlucose() {
        let readings = [makeReading(value: 80), makeReading(value: 100), makeReading(value: 120)]
        let stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
        #expect(stats.averageGlucose == 100)
        #expect(stats.readingCount == 3)
    }

    @Test("Time in range calculation")
    func timeInRange() {
        let readings = [
            makeReading(value: 60),   // out (low)
            makeReading(value: 90),   // in
            makeReading(value: 110),  // in
            makeReading(value: 150),  // out (high)
        ]
        let stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
        #expect(stats.timeInRange == 0.5)
    }

    @Test("CV% for stable glucose is low")
    func lowCV() {
        let readings = [makeReading(value: 99), makeReading(value: 100), makeReading(value: 101)]
        let stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
        #expect(stats.coefficientOfVariation < 2.0)
    }

    @Test("CV% for volatile glucose is high")
    func highCV() {
        let readings = [makeReading(value: 60), makeReading(value: 180), makeReading(value: 60)]
        let stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
        #expect(stats.coefficientOfVariation > 40)
    }

    // MARK: - Meal Score

    @Test("Meal score: no spike = high score")
    func mealScoreNoSpike() {
        let readings = [
            makeReading(value: 90, minutesAgo: 110),
            makeReading(value: 95, minutesAgo: 100),
            makeReading(value: 92, minutesAgo: 90),
        ]
        let result = GlucoseAnalyticsEngine.calculateMealScore(baseline: 90, readings: readings)
        #expect(result.score >= 80)
    }

    @Test("Meal score: big spike = low score")
    func mealScoreBigSpike() {
        let readings = [
            makeReading(value: 90, minutesAgo: 110),
            makeReading(value: 180, minutesAgo: 80),
            makeReading(value: 150, minutesAgo: 50),
        ]
        let result = GlucoseAnalyticsEngine.calculateMealScore(baseline: 90, readings: readings)
        #expect(result.score < 50)
        #expect(result.peak == 180)
    }

    @Test("Meal score: empty readings returns default")
    func mealScoreEmpty() {
        let result = GlucoseAnalyticsEngine.calculateMealScore(baseline: 90, readings: [])
        #expect(result.score == 50)
    }

    // MARK: - Stage Verification

    @Test("Stage verification: ketosis with low glucose = verified")
    func stageVerified() {
        let result = GlucoseAnalyticsEngine.verifyStage(stage: .ketosis, currentGlucose: 78)
        #expect(result.isVerified)
    }

    @Test("Stage verification: ketosis with high glucose = not verified")
    func stageNotVerified() {
        let result = GlucoseAnalyticsEngine.verifyStage(stage: .ketosis, currentGlucose: 130)
        #expect(!result.isVerified)
    }

    @Test("Stage verification covers all 7 stages")
    func allStagesCovered() {
        // Each stage has a valid glucose value within its expected range
        let testCases: [(FastingStage, Double)] = [
            (.fed, 120),
            (.earlyFasting, 110),
            (.fatBurning, 90),
            (.ketosis, 80),
            (.deepKetosis, 75),
            (.autophagy, 70),
            (.deepAutophagy, 65),
        ]
        for (stage, glucose) in testCases {
            let result = GlucoseAnalyticsEngine.verifyStage(stage: stage, currentGlucose: glucose)
            #expect(result.isVerified, "Stage \(stage) should be verified at \(glucose) mg/dL")
        }
    }

    // MARK: - Split Stats

    @Test("Split stats: mealReadingIDs override fasting record classification")
    func mealReadingIDsOverride() {
        let now = Date()
        let mealReading = GlucoseReading(
            recordId: "meal-1", systemTime: now, displayTime: now,
            value: 130, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
        )
        let fastingReading = GlucoseReading(
            recordId: "fast-1", systemTime: now.addingTimeInterval(-3600), displayTime: now.addingTimeInterval(-3600),
            value: 85, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
        )

        // Both readings fall within the fasting record
        let record = FastingRecord(plan: .sixteen8, startDate: now.addingTimeInterval(-7200))

        // Without mealReadingIDs: both classified as fasting
        let statsWithout = GlucoseAnalyticsEngine.computeSplitStats(
            readings: [mealReading, fastingReading], fastingRecords: [record]
        )
        #expect(statsWithout.eatingAverage == nil)
        #expect(statsWithout.fastingAverage != nil)

        // With mealReadingIDs: meal reading reclassified as eating
        let statsWith = GlucoseAnalyticsEngine.computeSplitStats(
            readings: [mealReading, fastingReading], fastingRecords: [record],
            mealReadingIDs: ["meal-1"]
        )
        #expect(statsWith.eatingAverage == 130)
        #expect(statsWith.fastingAverage == 85)
    }

    // MARK: - Weekly Insight

    @Test("Weekly insight with no data")
    func weeklyInsightEmpty() {
        let insight = GlucoseAnalyticsEngine.computeWeeklyInsight(readings: [], fastingRecords: [])
        #expect(insight.fastingSessionCount == 0)
        #expect(insight.averageFastingHours == 0)
    }
}
