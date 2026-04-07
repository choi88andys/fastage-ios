//
//  FastingRecord.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

@Model
final class FastingRecord {
    var id: UUID
    var planRawValue: String
    var startDate: Date
    var endDate: Date?
    var targetDuration: TimeInterval
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        plan: FastingPlan,
        startDate: Date,
        endDate: Date? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.planRawValue = plan.rawValue
        self.startDate = startDate
        self.endDate = endDate
        self.targetDuration = plan.fastingDuration
        self.isCompleted = isCompleted
    }

    var plan: FastingPlan? {
        FastingPlan(rawValue: planRawValue)
    }

    var actualDuration: TimeInterval {
        let end = endDate ?? Date()
        return end.timeIntervalSince(startDate)
    }

    var completionRate: Double {
        min(actualDuration / targetDuration, 1.0)
    }

    var isActive: Bool {
        endDate == nil
    }
}
