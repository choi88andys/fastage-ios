//
//  FastingActivityAttributes.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

#if canImport(ActivityKit)
import ActivityKit
import Foundation

struct FastingActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var progress: Double
        var isCompleted: Bool
        var stageName: String
    }

    var planName: String
    var startDate: Date
    var targetDuration: TimeInterval
}
#endif
