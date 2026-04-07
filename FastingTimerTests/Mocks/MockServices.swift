//
//  MockServices.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import StoreKit
@testable import FastingTimer

// MARK: - Mock Notification Service

@MainActor
final class MockNotificationService: NotificationServiceProtocol {
    var isAuthorized = false

    var requestAuthorizationCalled = false
    var requestAuthorizationResult = true
    var scheduledDate: Date?
    var cancelCalled = false

    func requestAuthorization() async -> Bool {
        requestAuthorizationCalled = true
        isAuthorized = requestAuthorizationResult
        return requestAuthorizationResult
    }

    func checkAuthorizationStatus() async {
        // No-op in tests
    }

    func scheduleFastingComplete(at date: Date) {
        scheduledDate = date
    }

    func cancelFastingNotification() {
        cancelCalled = true
    }
}

// MARK: - Mock StoreKit Service

@MainActor
final class MockStoreKitService: StoreKitServiceProtocol {
    var products: [Product] = []
    var isPremium = false
    var purchaseInProgress = false
    var weeklyProduct: Product?
    var yearlyProduct: Product?

    var loadProductsCalled = false
    var purchaseCalled = false
    var restoreCalled = false
    var updatePremiumStatusCalled = false
    var purchaseResult = true

    func loadProducts() async {
        loadProductsCalled = true
    }

    func purchase(_ product: Product) async throws -> Bool {
        purchaseCalled = true
        return purchaseResult
    }

    func restorePurchases() async {
        restoreCalled = true
    }

    func updatePremiumStatus() async {
        updatePremiumStatusCalled = true
    }
}

// MARK: - Mock Dexcom Service

@MainActor
final class MockDexcomService: DexcomServiceProtocol {
    var isConnected = false
    var isLoading = false
    var lastError: String?

    var authenticateCalled = false
    var disconnectCalled = false
    var fetchEGVsCalled = false
    var fetchEventsCalled = false

    var stubbedReadings: [GlucoseReading] = []
    var stubbedEvents: [GlucoseEvent] = []
    var stubbedError: Error?

    func authenticate() async throws {
        authenticateCalled = true
        if let error = stubbedError { throw error }
        isConnected = true
    }

    func disconnect() {
        disconnectCalled = true
        isConnected = false
    }

    func fetchEGVs(startDate: Date, endDate: Date) async throws -> [GlucoseReading] {
        fetchEGVsCalled = true
        if let error = stubbedError { throw error }
        return stubbedReadings
    }

    func fetchEvents(startDate: Date, endDate: Date) async throws -> [GlucoseEvent] {
        fetchEventsCalled = true
        if let error = stubbedError { throw error }
        return stubbedEvents
    }

    func fetchDataRange() async throws -> DexcomDataRange {
        if let error = stubbedError { throw error }
        return DexcomDataRange(calibrations: nil, egvs: nil, events: nil)
    }
}

// MARK: - Mock HealthKit Service

@MainActor
final class MockHealthKitService: HealthKitServiceProtocol {
    var isAvailable = true
    var isAuthorized = false
    var weightEntries: [HealthKitService.WeightEntry] = []
    var latestWeight: Double?
    var weightChangeInPeriod: Double?
    var glucoseEntries: [HealthKitService.GlucoseHealthKitEntry] = []
    var glucoseReadings: [GlucoseReading] = []
    var hasGlucoseData: Bool { !glucoseEntries.isEmpty }
    var latestGlucose: HealthKitService.GlucoseHealthKitEntry? { glucoseEntries.last }
    var isGlucoseMonitoring = false
    var glucoseTrendRate: Double?
    var glucoseTrendDirection: GlucoseTrend = .unknown
    var minutesSinceLastReading: Int?

    var requestAuthorizationCalled = false
    var requestAuthorizationResult = true
    var fetchWeightDataCalled = false
    var fetchGlucoseDataCalled = false
    var saveWeightCalled = false
    var saveWeightResult = true

    func requestAuthorization() async -> Bool {
        requestAuthorizationCalled = true
        isAuthorized = requestAuthorizationResult
        return requestAuthorizationResult
    }

    func checkAuthorizationStatus() {
        // No-op in tests
    }

    func fetchWeightData(days: Int) async {
        fetchWeightDataCalled = true
    }

    func fetchGlucoseData(days: Int) async {
        fetchGlucoseDataCalled = true
    }

    func startGlucoseMonitoring() {
        isGlucoseMonitoring = true
    }

    func stopGlucoseMonitoring() {
        isGlucoseMonitoring = false
    }

    func saveWeight(_ weightKg: Double) async -> Bool {
        saveWeightCalled = true
        return saveWeightResult
    }

    func connectAndFetch() async {
        let granted = await requestAuthorization()
        if granted {
            await fetchWeightData(days: 30)
            await fetchGlucoseData(days: 30)
        }
    }
}

// MARK: - Mock Live Activity Service

@MainActor
final class MockLiveActivityService: LiveActivityServiceProtocol {
    var isSupported = true
    var hasActiveActivity = false

    var startCalled = false
    var startPlan: FastingPlan?
    var updateCalled = false
    var stopCalled = false

    func start(plan: FastingPlan, startDate: Date) {
        startCalled = true
        startPlan = plan
        hasActiveActivity = true
    }

    func update(progress: Double, isCompleted: Bool, stageName: String) {
        updateCalled = true
    }

    func stop() {
        stopCalled = true
        hasActiveActivity = false
    }

    func reconnectIfNeeded() {
        // No-op in tests
    }
}

// MARK: - Mock Watch Connectivity Service

#if os(iOS)
final class MockWatchConnectivityService: WatchConnectivityServiceProtocol {
    var isReachable = false
    var pendingAction: WatchAction = .none

    var sendTimerStateCalled = false
    var lastSentIsActive: Bool?
    var lastSentPlanRawValue: String?

    func sendTimerState(
        isActive: Bool,
        planRawValue: String,
        startDate: Date?,
        targetDuration: TimeInterval,
        stageName: String
    ) {
        sendTimerStateCalled = true
        lastSentIsActive = isActive
        lastSentPlanRawValue = planRawValue
    }
}
#endif
