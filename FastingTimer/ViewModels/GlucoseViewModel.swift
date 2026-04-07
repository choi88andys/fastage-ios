//
//  GlucoseViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData
import os

@MainActor
@Observable
final class GlucoseViewModel {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "GlucoseVM")

    // MARK: - State

    var latestReading: GlucoseReading?
    var sessionReadings: [GlucoseReading] = []
    var stats: GlucoseAnalyticsEngine.GlucoseStats?
    var stageVerification: StageVerification?
    var latestMealScore: MealResponseScore?
    var weeklyInsight: WeeklyInsight?
    var isLoading = false
    var error: String?

    // MARK: - Dependencies

    let dexcomService: any DexcomServiceProtocol
    let storeKitService: any StoreKitServiceProtocol

    private var refreshTask: Task<Void, Never>?

    init(dexcomService: any DexcomServiceProtocol, storeKitService: any StoreKitServiceProtocol) {
        self.dexcomService = dexcomService
        self.storeKitService = storeKitService
    }

    /// CGM features are available when user has Premium AND Dexcom is connected.
    var isAvailable: Bool {
        storeKitService.isPremium && dexcomService.isConnected
    }

    // MARK: - Data Fetching

    func fetchLatestGlucose() async {
        guard isAvailable else { return }
        do {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-Values.glucoseRefreshInterval * 2)
            let readings = try await dexcomService.fetchEGVs(startDate: startDate, endDate: endDate)
            latestReading = readings.last
            error = nil
        } catch {
            logger.error("Failed to fetch latest glucose: \(error.localizedDescription)")
            self.error = error.localizedDescription
        }
    }

    func fetchSessionReadings(fastingStartDate: Date) async {
        guard isAvailable else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            sessionReadings = try await dexcomService.fetchEGVs(
                startDate: fastingStartDate, endDate: Date()
            )
            error = nil
        } catch {
            logger.error("Failed to fetch session readings: \(error.localizedDescription)")
            self.error = error.localizedDescription
        }
    }

    /// Fetch readings for a date range and compute stats.
    func fetchAndComputeStats(
        days: Int,
        fastingRecords: [FastingRecord] = []
    ) async {
        guard isAvailable else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let endDate = Date()
            let startDate = Calendar.current.date(byAdding: .day, value: -days, to: endDate)!
            let readings = try await dexcomService.fetchEGVs(startDate: startDate, endDate: endDate)

            if fastingRecords.isEmpty {
                stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
            } else {
                stats = GlucoseAnalyticsEngine.computeSplitStats(
                    readings: readings, fastingRecords: fastingRecords
                )
            }
            weeklyInsight = GlucoseAnalyticsEngine.computeWeeklyInsight(
                readings: readings, fastingRecords: fastingRecords
            )
            error = nil
        } catch {
            logger.error("Failed to fetch stats: \(error.localizedDescription)")
            self.error = error.localizedDescription
        }
    }

    func computeStats(readings: [GlucoseReading], fastingRecords: [FastingRecord] = []) {
        if fastingRecords.isEmpty {
            stats = GlucoseAnalyticsEngine.computeStats(readings: readings)
        } else {
            stats = GlucoseAnalyticsEngine.computeSplitStats(
                readings: readings, fastingRecords: fastingRecords
            )
        }
    }

    func verifyStage(_ stage: FastingStage) {
        guard let reading = latestReading else {
            stageVerification = nil
            return
        }
        stageVerification = GlucoseAnalyticsEngine.verifyStage(
            stage: stage, currentGlucose: reading.value
        )
    }

    /// Calculate meal response score retroactively from stored EGV data.
    func calculateMealScore(
        baseline: Double,
        postMealReadings: [GlucoseReading],
        fastingRecordId: UUID?,
        modelContext: ModelContext
    ) {
        let result = GlucoseAnalyticsEngine.calculateMealScore(
            baseline: baseline, readings: postMealReadings
        )
        let score = MealResponseScore(
            score: result.score,
            baselineGlucose: baseline,
            peakGlucose: result.peak,
            recoveryMinutes: result.recoveryMinutes,
            fastingRecordId: fastingRecordId
        )
        modelContext.insert(score)
        try? modelContext.save()
        latestMealScore = score
        logger.info("Meal score calculated: \(result.score)")
    }

    // MARK: - Auto Refresh (foreground only)

    func startAutoRefresh(fastingStartDate: Date?) {
        stopAutoRefresh()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.fetchLatestGlucose()
                if let start = fastingStartDate {
                    await self?.fetchSessionReadings(fastingStartDate: start)
                }
                try? await Task.sleep(for: .seconds(Values.glucoseRefreshInterval))
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }
}
