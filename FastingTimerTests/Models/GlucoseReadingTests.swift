//
//  GlucoseReadingTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("GlucoseReading Tests")
struct GlucoseReadingTests {

    @Test("GlucoseTrend SF symbols mapping")
    func trendSymbols() {
        #expect(GlucoseTrend.flat.sfSymbol == "arrow.right")
        #expect(GlucoseTrend.singleUp.sfSymbol == "arrow.up.right")
        #expect(GlucoseTrend.doubleDown.sfSymbol == "arrow.down")
    }

    @Test("GlucoseTrend rising/falling classification")
    func trendDirection() {
        #expect(GlucoseTrend.doubleUp.isRising)
        #expect(GlucoseTrend.singleUp.isRising)
        #expect(!GlucoseTrend.flat.isRising)
        #expect(GlucoseTrend.singleDown.isFalling)
        #expect(!GlucoseTrend.flat.isFalling)
    }

    @Test("GlucoseRange classification")
    func glucoseRange() {
        #expect(GlucoseRange(mgDL: 65) == .low)
        #expect(GlucoseRange(mgDL: 85) == .normal)
        #expect(GlucoseRange(mgDL: 120) == .elevated)
        #expect(GlucoseRange(mgDL: 180) == .high)
    }

    @Test("mg/dL to mmol/L conversion")
    func mmolConversion() {
        let reading = GlucoseReading(
            recordId: "1", systemTime: Date(), displayTime: Date(),
            value: 100, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
        )
        #expect(abs(reading.mmolL - 5.55) < 0.01)
    }

    @Test("Decode EGV JSON response")
    func decodeEGV() throws {
        let json = """
        {
            "recordType": "egv",
            "recordVersion": "3.0",
            "records": [{
                "recordId": "abc123",
                "systemTime": "2026-03-23T10:00:00Z",
                "displayTime": "2026-03-23T10:00:00Z",
                "value": 95.0,
                "trendRate": -0.5,
                "trend": "FortyFiveDown",
                "unit": "mg/dL",
                "rateUnit": "mg/dL/min"
            }]
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(DexcomEGVResponse.self, from: json)
        #expect(response.records.count == 1)
        #expect(response.records[0].value == 95.0)
        #expect(response.records[0].trend == .fortyFiveDown)
        #expect(response.records[0].range == .normal)
    }

    @Test("MealResponseScore spike magnitude")
    func mealScoreSpike() {
        let score = MealResponseScore(
            score: 75, baselineGlucose: 85, peakGlucose: 140, recoveryMinutes: 45
        )
        #expect(score.spikeMagnitude == 55)
    }
}
