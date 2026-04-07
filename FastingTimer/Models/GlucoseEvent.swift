//
//  GlucoseEvent.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

/// Event types from Dexcom API V3 /events endpoint.
enum GlucoseEventType: String, Codable {
    case carbs
    case insulin
    case exercise
    case health
    case unknown

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = GlucoseEventType(rawValue: rawValue) ?? .unknown
    }
}

/// A single event from Dexcom API V3.
struct GlucoseEvent: Codable, Identifiable {
    let recordId: String
    let systemTime: Date
    let displayTime: Date
    let eventType: GlucoseEventType
    let eventSubType: String?
    let value: Double?
    let unit: String?

    var id: String { recordId }
}

/// Wrapper for Dexcom API events response.
struct DexcomEventsResponse: Codable {
    let recordType: String?
    let recordVersion: String?
    let records: [GlucoseEvent]
}

/// Wrapper for Dexcom API data range response.
struct DexcomDataRange: Codable {
    struct DateRange: Codable {
        let start: DexcomDateValue?
        let end: DexcomDateValue?
    }

    struct DexcomDateValue: Codable {
        let systemTime: Date
        let displayTime: Date
    }

    let calibrations: DateRange?
    let egvs: DateRange?
    let events: DateRange?
}
