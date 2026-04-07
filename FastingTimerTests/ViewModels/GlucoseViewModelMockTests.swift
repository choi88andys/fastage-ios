//
//  GlucoseViewModelMockTests.swift
//  FastingTimerTests
//
//  Tests using mock services to verify GlucoseViewModel behavior.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("GlucoseViewModel Mock Tests")
@MainActor
struct GlucoseViewModelMockTests {

    private func makeVM(
        isConnected: Bool = true,
        isPremium: Bool = true
    ) -> (GlucoseViewModel, MockDexcomService, MockStoreKitService) {
        let dexcom = MockDexcomService()
        dexcom.isConnected = isConnected
        let storeKit = MockStoreKitService()
        storeKit.isPremium = isPremium
        let vm = GlucoseViewModel(dexcomService: dexcom, storeKitService: storeKit)
        return (vm, dexcom, storeKit)
    }

    private func makeReading(value: Double, minutesAgo: Int = 0) -> GlucoseReading {
        GlucoseReading(
            recordId: UUID().uuidString,
            systemTime: Date().addingTimeInterval(TimeInterval(-minutesAgo * 60)),
            displayTime: Date().addingTimeInterval(TimeInterval(-minutesAgo * 60)),
            value: value, trendRate: nil, trend: .flat, unit: "mg/dL", rateUnit: nil
        )
    }

    @Test("isAvailable is true when both CGM Pro and connected")
    func isAvailableTrue() {
        let (vm, _, _) = makeVM()
        #expect(vm.isAvailable)
    }

    @Test("isAvailable is false without CGM Pro")
    func isAvailableFalseNoCGM() {
        let (vm, _, _) = makeVM(isPremium: false)
        #expect(!vm.isAvailable)
    }

    @Test("isAvailable is false without connection")
    func isAvailableFalseNoConnection() {
        let (vm, _, _) = makeVM(isConnected: false)
        #expect(!vm.isAvailable)
    }

    @Test("fetchLatestGlucose stores reading from service")
    func fetchLatestStoresReading() async {
        let (vm, dexcom, _) = makeVM()
        dexcom.stubbedReadings = [makeReading(value: 95)]
        await vm.fetchLatestGlucose()
        #expect(vm.latestReading != nil)
        #expect(vm.latestReading?.value == 95)
        #expect(dexcom.fetchEGVsCalled)
    }

    @Test("fetchLatestGlucose sets error on failure")
    func fetchLatestSetsError() async {
        let (vm, dexcom, _) = makeVM()
        dexcom.stubbedError = DexcomError.rateLimited
        await vm.fetchLatestGlucose()
        #expect(vm.error != nil)
    }

    @Test("fetchLatestGlucose skips when unavailable")
    func fetchLatestSkipsWhenUnavailable() async {
        let (vm, dexcom, _) = makeVM(isPremium: false)
        await vm.fetchLatestGlucose()
        #expect(!dexcom.fetchEGVsCalled)
    }

    @Test("fetchSessionReadings populates sessionReadings")
    func fetchSessionReadingsPopulates() async {
        let (vm, dexcom, _) = makeVM()
        dexcom.stubbedReadings = [
            makeReading(value: 85, minutesAgo: 30),
            makeReading(value: 90, minutesAgo: 15),
        ]
        await vm.fetchSessionReadings(fastingStartDate: Date().addingTimeInterval(-3600))
        #expect(vm.sessionReadings.count == 2)
        #expect(!vm.isLoading)
    }

    @Test("fetchAndComputeStats sets stats")
    func fetchAndComputeStatsSetsStats() async {
        let (vm, dexcom, _) = makeVM()
        dexcom.stubbedReadings = [
            makeReading(value: 80, minutesAgo: 120),
            makeReading(value: 100, minutesAgo: 60),
            makeReading(value: 90, minutesAgo: 0),
        ]
        await vm.fetchAndComputeStats(days: 7)
        #expect(vm.stats != nil)
        #expect(vm.stats?.readingCount == 3)
    }

    @Test("verifyStage sets verification when reading exists")
    func verifyStageWithReading() {
        let (vm, _, _) = makeVM()
        vm.latestReading = makeReading(value: 70)
        vm.verifyStage(.ketosis)
        #expect(vm.stageVerification != nil)
    }
}
