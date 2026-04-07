//
//  GlucoseReading.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftUI

/// Trend direction for glucose readings (from Dexcom EGV or calculated from HealthKit).
enum GlucoseTrend: String, Codable, CaseIterable {
    case doubleUp = "DoubleUp"
    case singleUp = "SingleUp"
    case fortyFiveUp = "FortyFiveUp"
    case flat = "Flat"
    case fortyFiveDown = "FortyFiveDown"
    case singleDown = "SingleDown"
    case doubleDown = "DoubleDown"
    case unknown = "unknown"

    /// SF Symbol name for trend arrow display.
    var sfSymbol: String {
        switch self {
        case .doubleUp:      return "arrow.up"
        case .singleUp:      return "arrow.up.right"
        case .fortyFiveUp:   return "arrow.up.forward"
        case .flat:          return "arrow.right"
        case .fortyFiveDown: return "arrow.down.forward"
        case .singleDown:    return "arrow.down.right"
        case .doubleDown:    return "arrow.down"
        case .unknown:       return "questionmark"
        }
    }

    var color: Color {
        switch self {
        case .doubleUp, .doubleDown: return DesignSystem.Colors.destructive
        case .singleUp, .singleDown: return DesignSystem.Colors.eatingWindow
        case .fortyFiveUp, .fortyFiveDown: return DesignSystem.Colors.textSecondary
        case .flat: return DesignSystem.Colors.fastingActive
        case .unknown: return DesignSystem.Colors.textTertiary
        }
    }

    var isRising: Bool {
        switch self {
        case .doubleUp, .singleUp, .fortyFiveUp: return true
        default: return false
        }
    }

    var isFalling: Bool {
        switch self {
        case .doubleDown, .singleDown, .fortyFiveDown: return true
        default: return false
        }
    }
}

/// Glucose range classification for UI color coding.
enum GlucoseRange: Equatable {
    case low        // < 70 mg/dL
    case normal     // 70-100 mg/dL
    case elevated   // 100-140 mg/dL
    case high       // > 140 mg/dL

    init(mgDL: Double) {
        switch mgDL {
        case ..<Values.glucoseNormalMin:     self = .low
        case ..<Values.glucoseNormalMax:     self = .normal
        case ..<Values.glucoseElevatedMax:   self = .elevated
        default:                             self = .high
        }
    }
}

/// Origin of a glucose reading for display differentiation in unified charts.
enum GlucoseSource: String, Codable, Equatable {
    case manual      // User-entered via GlucoseEntry
    case healthKit   // CGM apps synced through HealthKit
    case dexcom      // Dexcom V3 API direct
}

/// A single glucose reading from any source (Dexcom API, HealthKit, or manual entry).
struct GlucoseReading: Codable, Identifiable, Equatable {
    let recordId: String
    let systemTime: Date
    let displayTime: Date
    let value: Double
    let trendRate: Double?
    let trend: GlucoseTrend
    let unit: String
    let rateUnit: String?
    var source: GlucoseSource

    init(
        recordId: String,
        systemTime: Date,
        displayTime: Date,
        value: Double,
        trendRate: Double?,
        trend: GlucoseTrend,
        unit: String,
        rateUnit: String?,
        source: GlucoseSource = .dexcom
    ) {
        self.recordId = recordId
        self.systemTime = systemTime
        self.displayTime = displayTime
        self.value = value
        self.trendRate = trendRate
        self.trend = trend
        self.unit = unit
        self.rateUnit = rateUnit
        self.source = source
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        recordId = try container.decode(String.self, forKey: .recordId)
        systemTime = try container.decode(Date.self, forKey: .systemTime)
        displayTime = try container.decode(Date.self, forKey: .displayTime)
        value = try container.decode(Double.self, forKey: .value)
        trendRate = try container.decodeIfPresent(Double.self, forKey: .trendRate)
        trend = try container.decode(GlucoseTrend.self, forKey: .trend)
        unit = try container.decode(String.self, forKey: .unit)
        rateUnit = try container.decodeIfPresent(String.self, forKey: .rateUnit)
        source = try container.decodeIfPresent(GlucoseSource.self, forKey: .source) ?? .dexcom
    }

    var id: String { recordId }

    var range: GlucoseRange {
        GlucoseRange(mgDL: value)
    }

    var mmolL: Double {
        value / 18.0182
    }

    var isContinuous: Bool {
        source == .healthKit || source == .dexcom
    }
}

/// Wrapper for Dexcom API paginated EGV response.
struct DexcomEGVResponse: Codable {
    let recordType: String?
    let recordVersion: String?
    let records: [GlucoseReading]
}
