//
//  ServiceProtocols.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import StoreKit

// MARK: - Notification Service

/// Abstracts push notification scheduling for testability.
@MainActor
protocol NotificationServiceProtocol: AnyObject {
    var isAuthorized: Bool { get }

    @discardableResult
    func requestAuthorization() async -> Bool
    func checkAuthorizationStatus() async
    func scheduleFastingComplete(at date: Date)
    func cancelFastingNotification()
}

// MARK: - HealthKit Service

/// Abstracts HealthKit weight and glucose data access for testability.
@MainActor
protocol HealthKitServiceProtocol: AnyObject {
    var isAvailable: Bool { get }
    var isAuthorized: Bool { get }
    var weightEntries: [HealthKitService.WeightEntry] { get }
    var latestWeight: Double? { get }
    var weightChangeInPeriod: Double? { get }
    var glucoseEntries: [HealthKitService.GlucoseHealthKitEntry] { get }
    var glucoseReadings: [GlucoseReading] { get }
    var hasGlucoseData: Bool { get }
    var latestGlucose: HealthKitService.GlucoseHealthKitEntry? { get }
    var isGlucoseMonitoring: Bool { get }
    var glucoseTrendRate: Double? { get }
    var glucoseTrendDirection: GlucoseTrend { get }
    var minutesSinceLastReading: Int? { get }

    @discardableResult
    func requestAuthorization() async -> Bool
    func checkAuthorizationStatus()
    func fetchWeightData(days: Int) async
    func fetchGlucoseData(days: Int) async
    func startGlucoseMonitoring()
    func stopGlucoseMonitoring()
    func saveWeight(_ weightKg: Double) async -> Bool
    func connectAndFetch() async
}

// MARK: - StoreKit Service

/// Abstracts in-app purchase operations for testability.
@MainActor
protocol StoreKitServiceProtocol: AnyObject {
    var products: [Product] { get }
    var isPremium: Bool { get }
    var purchaseInProgress: Bool { get }
    var weeklyProduct: Product? { get }
    var yearlyProduct: Product? { get }

    func loadProducts() async
    func purchase(_ product: Product) async throws -> Bool
    func restorePurchases() async
    func updatePremiumStatus() async
}

// MARK: - Dexcom Service

/// Abstracts Dexcom CGM API access for testability.
@MainActor
protocol DexcomServiceProtocol: AnyObject {
    var isConnected: Bool { get }
    var isLoading: Bool { get }
    var lastError: String? { get }

    func authenticate() async throws
    func disconnect()
    func fetchEGVs(startDate: Date, endDate: Date) async throws -> [GlucoseReading]
    func fetchEvents(startDate: Date, endDate: Date) async throws -> [GlucoseEvent]
    func fetchDataRange() async throws -> DexcomDataRange
}

// MARK: - Live Activity Service

/// Abstracts Live Activity lifecycle for testability.
@MainActor
protocol LiveActivityServiceProtocol: AnyObject {
    var isSupported: Bool { get }
    var hasActiveActivity: Bool { get }

    func start(plan: FastingPlan, startDate: Date)
    func update(progress: Double, isCompleted: Bool, stageName: String)
    func stop()
    func reconnectIfNeeded()
}

// MARK: - Watch Connectivity Service

/// Abstracts WatchConnectivity for testability (iOS only).
#if os(iOS)
enum WatchAction: Equatable {
    case none
    case start(String)
    case stop
}

@MainActor protocol WatchConnectivityServiceProtocol: AnyObject {
    var isReachable: Bool { get }
    var pendingAction: WatchAction { get set }

    func sendTimerState(
        isActive: Bool,
        planRawValue: String,
        startDate: Date?,
        targetDuration: TimeInterval,
        stageName: String
    )
}
#endif
