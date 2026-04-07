//
//  SchemaV1.swift
//  FastingTimer
//
//  Baseline schema version capturing initial model definitions.
//  All future schema changes MUST go through VersionedSchema + SchemaMigrationPlan.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

enum SchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            FastingRecord.self,
            GlucoseEntry.self,
            MealLog.self,
            ExerciseLog.self,
            MealResponseScore.self,
        ]
    }
}
