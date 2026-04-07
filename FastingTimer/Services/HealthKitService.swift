//
//  HealthKitService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import HealthKit
import os

@MainActor
@Observable
final class HealthKitService: HealthKitServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "HealthKit")
    private let healthStore = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    var isAuthorized = false
    var weightEntries: [WeightEntry] = []
    var latestWeight: Double?
    var glucoseEntries: [GlucoseHealthKitEntry] = []
    var isGlucoseMonitoring = false

    // Anchor for incremental glucose fetches
    private var glucoseAnchor: HKQueryAnchor?
    private var glucoseObserverQuery: HKObserverQuery?
    private var glucoseAnchoredQuery: HKAnchoredObjectQuery?

    struct WeightEntry: Identifiable {
        let id = UUID()
        let date: Date
        let weightKg: Double
    }

    struct GlucoseHealthKitEntry: Identifiable {
        let id = UUID()
        let date: Date
        let valueMgDL: Double
        let source: String
    }

    private static let glucoseUnit = HKUnit.gramUnit(with: .milli).unitDivided(by: .literUnit(with: .deci))

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        guard isAvailable else {
            logger.warning("HealthKit not available on this device")
            return false
        }

        let weightType = HKQuantityType(.bodyMass)
        let glucoseType = HKQuantityType(.bloodGlucose)
        let typesToRead: Set<HKSampleType> = [weightType, glucoseType]
        let typesToWrite: Set<HKSampleType> = [weightType]

        do {
            try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)
            let status = healthStore.authorizationStatus(for: weightType)
            let authorized = status == .sharingAuthorized
            isAuthorized = authorized
            logger.info("HealthKit authorization: \(authorized)")
            return authorized
        } catch {
            logger.error("HealthKit authorization failed: \(error.localizedDescription)")
            return false
        }
    }

    func checkAuthorizationStatus() {
        guard isAvailable else { return }
        let weightType = HKQuantityType(.bodyMass)
        let status = healthStore.authorizationStatus(for: weightType)
        isAuthorized = status == .sharingAuthorized
    }

    // MARK: - Fetch Weight Data

    func fetchWeightData(days: Int = 30) async {
        guard isAvailable else { return }

        let weightType = HKQuantityType(.bodyMass)
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKQuantitySample], Error>) in
                let query = HKSampleQuery(
                    sampleType: weightType,
                    predicate: predicate,
                    limit: HKObjectQueryNoLimit,
                    sortDescriptors: [sortDescriptor]
                ) { _, results, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: results as? [HKQuantitySample] ?? [])
                    }
                }
                healthStore.execute(query)
            }

            let entries = samples.map { sample in
                WeightEntry(
                    date: sample.startDate,
                    weightKg: sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                )
            }

            weightEntries = entries
            latestWeight = entries.last?.weightKg
            logger.info("Fetched \(entries.count) weight entries")
        } catch {
            logger.error("Failed to fetch weight: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetch Blood Glucose Data (one-shot)

    func fetchGlucoseData(days: Int = 30) async {
        guard isAvailable else { return }

        let glucoseType = HKQuantityType(.bloodGlucose)
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKQuantitySample], Error>) in
                let query = HKSampleQuery(
                    sampleType: glucoseType,
                    predicate: predicate,
                    limit: HKObjectQueryNoLimit,
                    sortDescriptors: [sortDescriptor]
                ) { _, results, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: results as? [HKQuantitySample] ?? [])
                    }
                }
                healthStore.execute(query)
            }

            glucoseEntries = samples.map(Self.convertSample)
            logger.info("Fetched \(self.glucoseEntries.count) glucose entries from HealthKit")
        } catch {
            logger.error("Failed to fetch glucose: \(error.localizedDescription)")
        }
    }

    // MARK: - Real-Time Glucose Monitoring

    /// Start observing new glucose samples in real-time.
    /// Uses HKObserverQuery for change notifications + HKAnchoredObjectQuery for incremental fetches.
    func startGlucoseMonitoring() {
        guard isAvailable, !isGlucoseMonitoring else { return }

        let glucoseType = HKQuantityType(.bloodGlucose)

        // Enable background delivery so iOS wakes us when new glucose data arrives
        healthStore.enableBackgroundDelivery(for: glucoseType, frequency: .immediate) { [logger] success, error in
            if let error {
                logger.error("Background delivery failed: \(error.localizedDescription)")
            } else if success {
                logger.info("Background delivery enabled for blood glucose")
            }
        }

        // Observer query: fires whenever new glucose samples are added to HealthKit
        let observer = HKObserverQuery(sampleType: glucoseType, predicate: nil) { [weak self] _, completionHandler, error in
            if let error {
                self?.logger.error("Observer query error: \(error.localizedDescription)")
                completionHandler()
                return
            }

            // Fetch new samples on the main actor
            Task { @MainActor [weak self] in
                await self?.fetchIncrementalGlucose()
            }
            completionHandler()
        }

        healthStore.execute(observer)
        glucoseObserverQuery = observer
        isGlucoseMonitoring = true
        logger.info("Started real-time glucose monitoring")
    }

    /// Stop observing glucose changes.
    func stopGlucoseMonitoring() {
        if let observer = glucoseObserverQuery {
            healthStore.stop(observer)
            glucoseObserverQuery = nil
        }
        if let anchored = glucoseAnchoredQuery {
            healthStore.stop(anchored)
            glucoseAnchoredQuery = nil
        }
        isGlucoseMonitoring = false
        logger.info("Stopped glucose monitoring")
    }

    /// Fetch only NEW glucose samples since the last anchor point.
    private func fetchIncrementalGlucose() async {
        let glucoseType = HKQuantityType(.bloodGlucose)

        do {
            let (newSamples, deletedObjects, newAnchor) = try await withCheckedThrowingContinuation {
                (continuation: CheckedContinuation<([HKQuantitySample], [HKDeletedObject], HKQueryAnchor?), Error>) in

                let query = HKAnchoredObjectQuery(
                    type: glucoseType,
                    predicate: nil,
                    anchor: glucoseAnchor,
                    limit: HKObjectQueryNoLimit
                ) { _, added, deleted, anchor, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        let samples = (added as? [HKQuantitySample]) ?? []
                        continuation.resume(returning: (samples, deleted ?? [], anchor))
                    }
                }
                healthStore.execute(query)
            }

            glucoseAnchor = newAnchor

            if !newSamples.isEmpty {
                let newEntries = newSamples.map(Self.convertSample)
                glucoseEntries.append(contentsOf: newEntries)
                glucoseEntries.sort { $0.date < $1.date }
                logger.info("Incremental: +\(newSamples.count) glucose samples")
            }

            if !deletedObjects.isEmpty {
                // Can't match by HK UUID (we generate our own IDs), so full refetch
                logger.info("Incremental: \(deletedObjects.count) deletions — triggering full refetch")
                await fetchGlucoseData()
            }
        } catch {
            logger.error("Incremental glucose fetch failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Save Weight

    func saveWeight(_ weightKg: Double) async -> Bool {
        guard isAvailable, isAuthorized else { return false }

        let weightType = HKQuantityType(.bodyMass)
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: weightKg)
        let sample = HKQuantitySample(type: weightType, quantity: quantity, start: Date(), end: Date())

        do {
            try await healthStore.save(sample)
            await fetchWeightData()
            logger.info("Saved weight: \(weightKg) kg")
            return true
        } catch {
            logger.error("Failed to save weight: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Convenience

    func connectAndFetch() async {
        let granted = await requestAuthorization()
        if granted {
            await fetchWeightData()
            await fetchGlucoseData()
            startGlucoseMonitoring()
        }
    }

    // MARK: - Analytics

    var weightChangeInPeriod: Double? {
        guard weightEntries.count >= 2,
              let first = weightEntries.first?.weightKg,
              let last = weightEntries.last?.weightKg else { return nil }
        return last - first
    }

    var glucoseReadings: [GlucoseReading] {
        glucoseEntries.map { entry in
            GlucoseReading(
                recordId: entry.id.uuidString,
                systemTime: entry.date,
                displayTime: entry.date,
                value: entry.valueMgDL,
                trendRate: nil,
                trend: .unknown,
                unit: "mg/dL",
                rateUnit: nil,
                source: .healthKit
            )
        }
    }

    var hasGlucoseData: Bool {
        !glucoseEntries.isEmpty
    }

    var latestGlucose: GlucoseHealthKitEntry? {
        glucoseEntries.last
    }

    /// Calculate glucose trend from the last 2 readings (mg/dL per minute).
    var glucoseTrendRate: Double? {
        let recent = glucoseEntries.suffix(2)
        guard recent.count == 2 else { return nil }
        let entries = Array(recent)
        let timeDiff = entries[1].date.timeIntervalSince(entries[0].date) / 60.0 // minutes
        guard timeDiff > 0 else { return nil }
        return (entries[1].valueMgDL - entries[0].valueMgDL) / timeDiff
    }

    /// Trend direction calculated from recent readings.
    var glucoseTrendDirection: GlucoseTrend {
        guard let rate = glucoseTrendRate else { return .unknown }
        switch rate {
        case 3...:       return .doubleUp
        case 2..<3:      return .singleUp
        case 1..<2:      return .fortyFiveUp
        case -1..<1:     return .flat
        case -2..<(-1):  return .fortyFiveDown
        case -3..<(-2):  return .singleDown
        default:         return .doubleDown
        }
    }

    /// Minutes since last glucose reading.
    var minutesSinceLastReading: Int? {
        guard let latest = latestGlucose else { return nil }
        return Int(Date().timeIntervalSince(latest.date) / 60)
    }

    // MARK: - Private Helpers

    private static func convertSample(_ sample: HKQuantitySample) -> GlucoseHealthKitEntry {
        GlucoseHealthKitEntry(
            date: sample.startDate,
            valueMgDL: sample.quantity.doubleValue(for: glucoseUnit),
            source: sample.sourceRevision.source.name
        )
    }
}
