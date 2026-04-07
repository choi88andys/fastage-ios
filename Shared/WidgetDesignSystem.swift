//
//  WidgetDesignSystem.swift
//  Shared
//
//  Shared visual tokens for Widget and Watch targets.
//  Subset of the main app's DesignSystem — Primitive + Semantic layers only.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

enum WidgetDS {

    // MARK: - Colors

    enum Colors {
        static let active = Color(red: 0.20, green: 0.78, blue: 0.35)
        static let progress = Color(red: 1.00, green: 0.58, blue: 0.00)
        static let completed = Color(red: 0.20, green: 0.78, blue: 0.35)
        static let track = Color.gray.opacity(0.2)
        static let stageName = Color(red: 0.20, green: 0.78, blue: 0.35)
        static let textSecondary = Color.secondary
    }

    // MARK: - Ring

    enum Ring {
        static let smallSize: CGFloat = 90
        static let smallLineWidth: CGFloat = 6

        static let mediumSize: CGFloat = 85
        static let mediumLineWidth: CGFloat = 6

        static let watchSize: CGFloat = 110
        static let watchLineWidth: CGFloat = 6
    }

    // MARK: - Typography

    enum Typography {
        /// Timer inside small ring — sized to fit "12:34:56" within 90pt ring
        static let ringTimer: Font = .system(size: 15, weight: .bold, design: .rounded)
        /// Timer inside medium ring — sized to fit "12:34:56" within 85pt ring
        static let mediumTimer: Font = .system(size: 14, weight: .bold, design: .rounded)
        /// Percentage below timer in ring
        static let ringPercent: Font = .system(size: 9, weight: .medium, design: .rounded)
        /// Plan name (e.g., "12:12")
        static let planName: Font = .system(size: 10, design: .rounded)
        /// Stage name below ring
        static let stageName: Font = .system(size: 11, weight: .medium, design: .rounded)
        /// Detail labels
        static let detail: Font = .system(.caption, design: .rounded, weight: .semibold)
        static let detailSmall: Font = .system(.caption2, design: .rounded, weight: .medium)
    }

    // MARK: - Layout

    enum Layout {
        /// Minimum scale factor for timer text — prevents excessive shrinking
        static let timerMinScale: CGFloat = 0.7
    }
}
