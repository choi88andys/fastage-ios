//
//  GlucoseAnalyticsEngine.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

/// Pure computation engine for glucose analytics. No side effects, fully testable.
enum GlucoseAnalyticsEngine {

    /// Computed glucose statistics for a period.
    struct GlucoseStats: Equatable {
        let averageGlucose: Double
        let timeInRange: Double
        let coefficientOfVariation: Double
        let fastingAverage: Double?
        let eatingAverage: Double?
        let readingCount: Int
    }

    // MARK: - Statistics

    static func computeStats(
        readings: [GlucoseReading],
        rangeMin: Double = Values.glucoseTimeInRangeMin,
        rangeMax: Double = Values.glucoseTimeInRangeMax
    ) -> GlucoseStats {
        guard !readings.isEmpty else {
            return GlucoseStats(
                averageGlucose: 0, timeInRange: 0,
                coefficientOfVariation: 0, fastingAverage: nil,
                eatingAverage: nil, readingCount: 0
            )
        }

        let values = readings.map(\.value)
        let average = values.reduce(0, +) / Double(values.count)

        let inRangeCount = values.filter { $0 >= rangeMin && $0 <= rangeMax }.count
        let tir = Double(inRangeCount) / Double(values.count)

        let variance = values.map { pow($0 - average, 2) }.reduce(0, +) / Double(values.count)
        let stdDev = sqrt(variance)
        let cv = average > 0 ? (stdDev / average) * 100 : 0

        return GlucoseStats(
            averageGlucose: average,
            timeInRange: tir,
            coefficientOfVariation: cv,
            fastingAverage: nil,
            eatingAverage: nil,
            readingCount: values.count
        )
    }

    /// Compute stats split by fasting vs eating windows.
    /// `mealReadingIDs` overrides fasting-record lookup — readings the user explicitly
    /// tagged as meal-related (preMeal / postMeal) are always counted as eating.
    static func computeSplitStats(
        readings: [GlucoseReading],
        fastingRecords: [FastingRecord],
        mealReadingIDs: Set<String> = []
    ) -> GlucoseStats {
        var fastingValues: [Double] = []
        var eatingValues: [Double] = []

        for reading in readings {
            if mealReadingIDs.contains(reading.id) {
                eatingValues.append(reading.value)
                continue
            }
            let isFasting = fastingRecords.contains { record in
                reading.displayTime >= record.startDate &&
                reading.displayTime <= (record.endDate ?? Date())
            }
            if isFasting {
                fastingValues.append(reading.value)
            } else {
                eatingValues.append(reading.value)
            }
        }

        let baseStats = computeStats(readings: readings)
        let fastingAvg = fastingValues.isEmpty ? nil : fastingValues.reduce(0, +) / Double(fastingValues.count)
        let eatingAvg = eatingValues.isEmpty ? nil : eatingValues.reduce(0, +) / Double(eatingValues.count)

        return GlucoseStats(
            averageGlucose: baseStats.averageGlucose,
            timeInRange: baseStats.timeInRange,
            coefficientOfVariation: baseStats.coefficientOfVariation,
            fastingAverage: fastingAvg,
            eatingAverage: eatingAvg,
            readingCount: baseStats.readingCount
        )
    }

    // MARK: - Meal Response Score

    /// Calculate meal response score (0-100) from post-meal glucose readings.
    /// Higher score = better response (smaller spike, faster recovery).
    /// Calculated retroactively from stored EGV data, not from live monitoring.
    static func calculateMealScore(
        baseline: Double,
        readings: [GlucoseReading]
    ) -> (score: Int, peak: Double, recoveryMinutes: Double) {
        guard !readings.isEmpty else { return (score: 50, peak: baseline, recoveryMinutes: 0) }

        let peak = readings.map(\.value).max() ?? baseline
        let spikeMagnitude = max(peak - baseline, 0)

        let recoveryThreshold = baseline + 20
        let peakTime = readings.first { $0.value == peak }?.displayTime ?? readings[0].displayTime
        let recoveryReading = readings.first { $0.displayTime > peakTime && $0.value <= recoveryThreshold }
        let recoveryMinutes: Double
        if let recovery = recoveryReading {
            recoveryMinutes = recovery.displayTime.timeIntervalSince(peakTime) / 60
        } else {
            recoveryMinutes = Values.mealResponseWindowHours * 60
        }

        // Spike score: 0-50 (lower spike = higher score)
        let spikeScore = max(50 - spikeMagnitude, 0)
        // Recovery score: 0-50 (faster recovery = higher score)
        let recoveryScore = max(50 - (recoveryMinutes / 2.4), 0)

        let totalScore = Int(min(max(spikeScore + recoveryScore, 0), 100))

        return (score: totalScore, peak: peak, recoveryMinutes: recoveryMinutes)
    }

    // MARK: - Stage Verification

    /// Verify fasting stage with actual glucose data. Covers all 7 FastingStage cases.
    static func verifyStage(stage: FastingStage, currentGlucose: Double) -> StageVerification {
        let expectedRange: ClosedRange<Double>
        switch stage {
        case .fed:
            expectedRange = 90...200
        case .earlyFasting:
            expectedRange = 85...160
        case .fatBurning:
            expectedRange = 75...110
        case .ketosis:
            expectedRange = 65...95
        case .deepKetosis:
            expectedRange = 60...90
        case .autophagy:
            expectedRange = 55...85
        case .deepAutophagy:
            expectedRange = 50...80
        }

        let isVerified = expectedRange.contains(currentGlucose)
        return StageVerification(
            stage: stage,
            glucose: currentGlucose,
            isVerified: isVerified,
            expectedRange: expectedRange
        )
    }

    // MARK: - Weekly Insights

    /// Compute weekly insight comparing fasting duration to glucose stability.
    static func computeWeeklyInsight(
        readings: [GlucoseReading],
        fastingRecords: [FastingRecord]
    ) -> WeeklyInsight {
        let completedRecords = fastingRecords.filter { $0.endDate != nil }
        let totalFastingHours = completedRecords.reduce(0.0) { $0 + $1.actualDuration / 3600 }
        let avgFastingHours = completedRecords.isEmpty ? 0 : totalFastingHours / Double(completedRecords.count)
        let stats = computeStats(readings: readings)

        let trend: WeeklyInsight.Trend
        if stats.coefficientOfVariation < 20 {
            trend = .improving
        } else if stats.coefficientOfVariation < 30 {
            trend = .stable
        } else {
            trend = .declining
        }

        return WeeklyInsight(
            averageFastingHours: avgFastingHours,
            fastingSessionCount: completedRecords.count,
            averageGlucose: stats.averageGlucose,
            timeInRange: stats.timeInRange,
            glucoseVariability: stats.coefficientOfVariation,
            trend: trend
        )
    }
}

// MARK: - Supporting Types

struct StageVerification: Equatable {
    let stage: FastingStage
    let glucose: Double
    let isVerified: Bool
    let expectedRange: ClosedRange<Double>
}

struct WeeklyInsight: Equatable {
    enum Trend: String {
        case improving
        case stable
        case declining
    }

    let averageFastingHours: Double
    let fastingSessionCount: Int
    let averageGlucose: Double
    let timeInRange: Double
    let glucoseVariability: Double
    let trend: Trend
}
