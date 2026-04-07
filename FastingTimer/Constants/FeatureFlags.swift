//
//  FeatureFlags.swift
//  FastingTimer
//
//  Simple local feature flags for progressive rollout.
//  WHY: Dexcom CGM features are built but hidden until developer portal
//  approval is complete. Feature flags allow enabling without code changes.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum FeatureFlag {
    /// Dexcom CGM integration (API-based glucose monitoring).
    /// Hidden until Dexcom developer portal approval.
    static var isDexcomEnabled: Bool {
        UserDefaults.standard.bool(forKey: "feature.dexcom.enabled")
    }

    /// Enable detailed performance logging via MetricKit.
    static var isMetricKitVerbose: Bool {
        #if DEBUG
        return true
        #else
        return UserDefaults.standard.bool(forKey: "feature.metrickit.verbose")
        #endif
    }
}
