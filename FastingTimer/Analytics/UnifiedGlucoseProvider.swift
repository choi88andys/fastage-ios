//
//  UnifiedGlucoseProvider.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

/// Merges glucose readings from multiple sources (HealthKit CGM, manual entry)
/// into a single deduplicated, time-sorted array for unified chart display.
enum UnifiedGlucoseProvider {

    /// Merge HealthKit and manual glucose readings, removing duplicates.
    ///
    /// - Parameter deduplicationWindow: Time (seconds) within which two readings
    ///   at similar values are considered duplicates. Default 5 minutes.
    /// - Parameter deduplicationThreshold: Value difference (mg/dL) within which
    ///   two close-in-time readings are considered duplicates. Default 5 mg/dL.
    /// - Returns: Merged, deduplicated, time-sorted readings with source attribution.
    static func merge(
        healthKit: [GlucoseReading],
        manual: [GlucoseReading],
        deduplicationWindow: TimeInterval = 300,
        deduplicationThreshold: Double = 5
    ) -> [GlucoseReading] {
        guard !manual.isEmpty else { return healthKit.sorted(by: { $0.displayTime < $1.displayTime }) }
        guard !healthKit.isEmpty else { return manual.sorted(by: { $0.displayTime < $1.displayTime }) }

        // Find manual entries that are duplicates of HealthKit readings
        var duplicateManualIDs: Set<String> = []

        for manualReading in manual {
            let isDuplicate = healthKit.contains { hkReading in
                abs(hkReading.displayTime.timeIntervalSince(manualReading.displayTime)) < deduplicationWindow &&
                abs(hkReading.value - manualReading.value) < deduplicationThreshold
            }
            if isDuplicate {
                duplicateManualIDs.insert(manualReading.id)
            }
        }

        let dedupedManual = manual.filter { !duplicateManualIDs.contains($0.id) }
        return (healthKit + dedupedManual).sorted(by: { $0.displayTime < $1.displayTime })
    }

    /// Split merged readings by source type for chart rendering.
    /// Returns continuous (CGM line) and manual (dot markers) separately.
    static func splitBySource(_ readings: [GlucoseReading]) -> (continuous: [GlucoseReading], manual: [GlucoseReading]) {
        var continuous: [GlucoseReading] = []
        var manual: [GlucoseReading] = []
        for reading in readings {
            if reading.isContinuous {
                continuous.append(reading)
            } else {
                manual.append(reading)
            }
        }
        return (continuous, manual)
    }

    /// Filter readings to a specific time range (e.g., current fasting session).
    static func filter(_ readings: [GlucoseReading], since startDate: Date) -> [GlucoseReading] {
        readings.filter { $0.displayTime >= startDate }
    }
}
