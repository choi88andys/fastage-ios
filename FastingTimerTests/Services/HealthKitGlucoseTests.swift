//
//  HealthKitGlucoseTests.swift
//  FastingTimerTests
//
//  Tests for HealthKit glucose analytics: trend calculation, readings conversion, staleness.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("HealthKit Glucose Analytics Tests")
@MainActor
struct HealthKitGlucoseTests {

    // MARK: - Helpers

    private func makeService(entries: [HealthKitService.GlucoseHealthKitEntry] = []) -> MockHealthKitService {
        let service = MockHealthKitService()
        service.glucoseEntries = entries
        return service
    }

    private func makeEntry(minutesAgo: Int, value: Double) -> HealthKitService.GlucoseHealthKitEntry {
        HealthKitService.GlucoseHealthKitEntry(
            date: Date().addingTimeInterval(TimeInterval(-minutesAgo * 60)),
            valueMgDL: value,
            source: "Test CGM"
        )
    }

    // MARK: - Has Data

    @Test("hasGlucoseData false when empty")
    func noData() {
        let service = makeService()
        #expect(!service.hasGlucoseData)
    }

    @Test("hasGlucoseData true when entries exist")
    func hasData() {
        let service = makeService(entries: [makeEntry(minutesAgo: 5, value: 100)])
        #expect(service.hasGlucoseData)
    }

    // MARK: - Latest Glucose

    @Test("latestGlucose returns last entry")
    func latestGlucose() {
        let entries = [
            makeEntry(minutesAgo: 10, value: 90),
            makeEntry(minutesAgo: 5, value: 110)
        ]
        let service = makeService(entries: entries)
        #expect(service.latestGlucose?.valueMgDL == 110)
    }

    @Test("latestGlucose nil when empty")
    func latestGlucoseNil() {
        let service = makeService()
        #expect(service.latestGlucose == nil)
    }

    // MARK: - Glucose Readings Conversion

    @Test("glucoseReadings converts HealthKit entries to GlucoseReading")
    func readingsConversion() {
        let service = HealthKitService()
        service.glucoseEntries = [
            makeEntry(minutesAgo: 5, value: 100),
            makeEntry(minutesAgo: 10, value: 95)
        ]
        let readings = service.glucoseReadings
        #expect(readings.count == 2)
        #expect(readings[0].value == 100)
        #expect(readings[0].unit == "mg/dL")
    }

    // MARK: - Trend Rate

    @Test("Trend rate calculated from last 2 readings")
    func trendRate() {
        let service = HealthKitService()
        // 5 minutes apart, 10 mg/dL increase → 2 mg/dL/min
        service.glucoseEntries = [
            makeEntry(minutesAgo: 10, value: 100),
            makeEntry(minutesAgo: 5, value: 110)
        ]
        let rate = service.glucoseTrendRate
        #expect(rate != nil)
        #expect(abs(rate! - 2.0) < 0.1)
    }

    @Test("Trend rate nil with single reading")
    func trendRateSingle() {
        let service = HealthKitService()
        service.glucoseEntries = [makeEntry(minutesAgo: 5, value: 100)]
        #expect(service.glucoseTrendRate == nil)
    }

    @Test("Trend rate nil with no readings")
    func trendRateEmpty() {
        let service = HealthKitService()
        #expect(service.glucoseTrendRate == nil)
    }

    // MARK: - Trend Direction

    @Test("Flat trend for stable glucose")
    func flatTrend() {
        let service = HealthKitService()
        service.glucoseEntries = [
            makeEntry(minutesAgo: 10, value: 100),
            makeEntry(minutesAgo: 5, value: 100)
        ]
        #expect(service.glucoseTrendDirection == .flat)
    }

    @Test("Rising trend for increasing glucose")
    func risingTrend() {
        let service = HealthKitService()
        // 10 mg/dL over 5 min = 2 mg/dL/min → singleUp
        service.glucoseEntries = [
            makeEntry(minutesAgo: 10, value: 100),
            makeEntry(minutesAgo: 5, value: 110)
        ]
        #expect(service.glucoseTrendDirection.isRising)
    }

    @Test("Falling trend for decreasing glucose")
    func fallingTrend() {
        let service = HealthKitService()
        service.glucoseEntries = [
            makeEntry(minutesAgo: 10, value: 120),
            makeEntry(minutesAgo: 5, value: 108)
        ]
        #expect(service.glucoseTrendDirection.isFalling)
    }

    @Test("Unknown trend with no data")
    func unknownTrend() {
        let service = HealthKitService()
        #expect(service.glucoseTrendDirection == .unknown)
    }

    // MARK: - Minutes Since Last Reading

    @Test("Minutes since last reading calculated correctly")
    func minutesSince() {
        let service = HealthKitService()
        service.glucoseEntries = [makeEntry(minutesAgo: 7, value: 100)]
        let mins = service.minutesSinceLastReading
        #expect(mins != nil)
        #expect(abs(mins! - 7) <= 1) // within 1 minute tolerance
    }

    @Test("Minutes since nil with no readings")
    func minutesSinceNil() {
        let service = HealthKitService()
        #expect(service.minutesSinceLastReading == nil)
    }

    // MARK: - Analytics Engine Integration

    @Test("HealthKit glucose feeds into analytics engine")
    func analyticsIntegration() {
        let service = HealthKitService()
        service.glucoseEntries = (0..<20).map { i in
            makeEntry(minutesAgo: i * 5, value: Double.random(in: 80...120))
        }

        let stats = GlucoseAnalyticsEngine.computeStats(readings: service.glucoseReadings)
        #expect(stats.readingCount == 20)
        #expect(stats.averageGlucose > 0)
        #expect(stats.timeInRange >= 0 && stats.timeInRange <= 1)
    }
}
