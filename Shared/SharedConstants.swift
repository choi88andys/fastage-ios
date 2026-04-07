//
//  SharedConstants.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum SharedConstants {
    static let appGroupIdentifier = "group.com.andygile.fastingtimer"
    static let fastingStateKey = "currentFastingState"

    static var appGroupDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }
}
