//
//  FastingTimerMigrationPlan.swift
//  FastingTimer
//
//  Central migration plan for SwiftData schema evolution.
//  Add new VersionedSchema versions and migration stages here.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData

enum FastingTimerMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        // No migrations yet — this is the baseline.
        // Future example:
        // .lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)
        []
    }
}
