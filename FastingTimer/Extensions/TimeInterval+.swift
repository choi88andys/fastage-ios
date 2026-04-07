//
//  TimeInterval+.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

extension TimeInterval {
    var hours: Int {
        Int(self) / 3600
    }

    var minutes: Int {
        (Int(self) % 3600) / 60
    }

    var seconds: Int {
        Int(self) % 60
    }

    var formattedHMS: String {
        String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    var formattedHM: String {
        if self > 0 && self < 60 {
            return "< 1min"
        }
        return String(format: "%02d:%02d", hours, minutes)
    }

    func secondToHour() -> Double {
        self / 3600.0
    }
}
