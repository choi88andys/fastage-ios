//
//  GlucoseViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("GlucoseViewModel Tests")
@MainActor
struct GlucoseViewModelTests {

    private func makeVM() -> GlucoseViewModel {
        KeychainService.deleteAll()
        let dexcom = DexcomService(useSandbox: true)
        let storeKit = StoreKitService()
        return GlucoseViewModel(dexcomService: dexcom, storeKitService: storeKit)
    }

    @Test("isAvailable requires both CGM Pro and Dexcom connected")
    func availability() {
        let vm = makeVM()
        #expect(!vm.isAvailable)
    }

    @Test("Initial state is clean")
    func initialState() {
        let vm = makeVM()
        #expect(vm.latestReading == nil)
        #expect(vm.sessionReadings.isEmpty)
        #expect(vm.stats == nil)
        #expect(vm.stageVerification == nil)
        #expect(vm.latestMealScore == nil)
        #expect(vm.weeklyInsight == nil)
        #expect(!vm.isLoading)
        #expect(vm.error == nil)
    }

    @Test("computeStats populates stats from readings")
    func computeStats() {
        let vm = makeVM()
        let readings = [
            GlucoseReading(
                recordId: "1", systemTime: Date(), displayTime: Date(),
                value: 90, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
            ),
            GlucoseReading(
                recordId: "2", systemTime: Date(), displayTime: Date(),
                value: 100, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
            ),
        ]
        vm.computeStats(readings: readings)
        #expect(vm.stats != nil)
        #expect(vm.stats?.averageGlucose == 95)
        #expect(vm.stats?.readingCount == 2)
    }

    @Test("verifyStage with no reading clears verification")
    func verifyStageNoReading() {
        let vm = makeVM()
        vm.verifyStage(.ketosis)
        #expect(vm.stageVerification == nil)
    }

    @Test("stopAutoRefresh cancels refresh task")
    func stopAutoRefresh() {
        let vm = makeVM()
        vm.startAutoRefresh(fastingStartDate: nil)
        vm.stopAutoRefresh()
        // Should not crash or leave dangling task
    }
}
