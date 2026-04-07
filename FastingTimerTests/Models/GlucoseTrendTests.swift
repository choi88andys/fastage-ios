//
//  GlucoseTrendTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import SwiftUI
@testable import FastingTimer

@Suite("GlucoseTrend Tests")
struct GlucoseTrendTests {

    // MARK: - SF Symbol

    @Test("Each trend has a unique SF Symbol")
    func uniqueSymbols() {
        let symbols = GlucoseTrend.allCases.map(\.sfSymbol)
        #expect(Set(symbols).count == symbols.count)
    }

    @Test("Flat trend uses arrow.right")
    func flatSymbol() {
        #expect(GlucoseTrend.flat.sfSymbol == "arrow.right")
    }

    // MARK: - Color

    @Test("Rapid trends are destructive color")
    func rapidTrendColor() {
        #expect(GlucoseTrend.doubleUp.color == DesignSystem.Colors.destructive)
        #expect(GlucoseTrend.doubleDown.color == DesignSystem.Colors.destructive)
    }

    @Test("Moderate trends are eating window color")
    func moderateTrendColor() {
        #expect(GlucoseTrend.singleUp.color == DesignSystem.Colors.eatingWindow)
        #expect(GlucoseTrend.singleDown.color == DesignSystem.Colors.eatingWindow)
    }

    @Test("Flat trend is fasting active color")
    func flatTrendColor() {
        #expect(GlucoseTrend.flat.color == DesignSystem.Colors.fastingActive)
    }

    // MARK: - Direction

    @Test("Rising trends are correctly identified")
    func risingTrends() {
        #expect(GlucoseTrend.doubleUp.isRising)
        #expect(GlucoseTrend.singleUp.isRising)
        #expect(GlucoseTrend.fortyFiveUp.isRising)
        #expect(!GlucoseTrend.flat.isRising)
        #expect(!GlucoseTrend.singleDown.isRising)
    }

    @Test("Falling trends are correctly identified")
    func fallingTrends() {
        #expect(GlucoseTrend.doubleDown.isFalling)
        #expect(GlucoseTrend.singleDown.isFalling)
        #expect(GlucoseTrend.fortyFiveDown.isFalling)
        #expect(!GlucoseTrend.flat.isFalling)
        #expect(!GlucoseTrend.singleUp.isFalling)
    }
}
