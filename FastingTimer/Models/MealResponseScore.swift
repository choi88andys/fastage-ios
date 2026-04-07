//
//  MealResponseScore.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

@Model
final class MealResponseScore {
    var id: UUID
    var date: Date
    var score: Int
    var baselineGlucose: Double
    var peakGlucose: Double
    var recoveryMinutes: Double
    var fastingRecordId: UUID?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        score: Int,
        baselineGlucose: Double,
        peakGlucose: Double,
        recoveryMinutes: Double,
        fastingRecordId: UUID? = nil
    ) {
        self.id = id
        self.date = date
        self.score = score
        self.baselineGlucose = baselineGlucose
        self.peakGlucose = peakGlucose
        self.recoveryMinutes = recoveryMinutes
        self.fastingRecordId = fastingRecordId
    }

    var spikeMagnitude: Double {
        peakGlucose - baselineGlucose
    }
}
