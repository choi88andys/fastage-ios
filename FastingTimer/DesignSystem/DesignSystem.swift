//
//  DesignSystem.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//
//  Single source of truth for all visual tokens.
//  Views must reference the Semantic or Component layer only —
//  Primitive values are raw constants and must never appear in Views directly.
//
//  Architecture (Atlassian-style 3-layer):
//  ┌─ DesignSystem
//  │  ├─ Primitive    — raw palette, scale & radius (Semantic layer only)
//  │  ├─ Colors       — semantic color aliases with fasting-domain meaning
//  │  ├─ Spacing      — rhythm scale (6 steps)
//  │  ├─ Typography   — font scale
//  │  ├─ Radius       — corner-radius semantic tokens
//  │  └─ Component    — per-component token bundles (→ Semantic)
//

import SwiftUI

enum DesignSystem {

    // MARK: - Primitive (raw values — do NOT reference in Views)

    enum Primitive {

        enum Colors {
            // ── Green family (fasting active / progress) ────────────────────
            static let green400  = Color(red: 0.20, green: 0.78, blue: 0.35)  // #34C759
            static let green600  = Color(red: 0.15, green: 0.60, blue: 0.27)  // #269944
            static let green800  = Color(red: 0.10, green: 0.40, blue: 0.18)  // #1A662E

            // ── Orange family (eating window / warning) ─────────────────────
            static let orange400 = Color(red: 1.00, green: 0.58, blue: 0.00)  // #FF9500
            static let orange600 = Color(red: 0.84, green: 0.45, blue: 0.00)  // #D67300

            // ── Blue family (accent / interactive) ──────────────────────────
            static let blue400   = Color(red: 0.00, green: 0.48, blue: 1.00)  // #007AFF
            static let blue600   = Color(red: 0.00, green: 0.36, blue: 0.80)  // #005CCC

            // ── Purple family (premium) ─────────────────────────────────────
            static let purple400 = Color(red: 0.69, green: 0.32, blue: 0.87)  // #AF52DE
            static let purple600 = Color(red: 0.52, green: 0.20, blue: 0.70)  // #8533B3

            // ── Red family (stop / alert) ───────────────────────────────────
            static let red400    = Color(red: 1.00, green: 0.23, blue: 0.19)  // #FF3B30

            // ── Gray family ─────────────────────────────────────────────────
            static let gray50    = Color(red: 0.97, green: 0.97, blue: 0.98)  // #F8F8FA
            static let gray100   = Color(red: 0.94, green: 0.94, blue: 0.96)  // #F0F0F5
            static let gray200   = Color(red: 0.90, green: 0.90, blue: 0.92)  // #E5E5EB
            static let gray400   = Color(red: 0.68, green: 0.68, blue: 0.70)  // #AEAEB2
            static let gray600   = Color(red: 0.44, green: 0.44, blue: 0.46)  // #707075
            static let gray800   = Color(red: 0.22, green: 0.22, blue: 0.24)  // #38383D
            static let gray900   = Color(red: 0.11, green: 0.11, blue: 0.12)  // #1C1C1F

            // ── Neutral ─────────────────────────────────────────────────────
            static let white     = Color.white
            static let black     = Color.black
        }

        enum FontSize {
            static let pt11: CGFloat = 11
            static let pt12: CGFloat = 12
            static let pt13: CGFloat = 13
            static let pt14: CGFloat = 14
            static let pt15: CGFloat = 15
            static let pt16: CGFloat = 16
            static let pt17: CGFloat = 17
            static let pt20: CGFloat = 20
            static let pt24: CGFloat = 24
            static let pt28: CGFloat = 28
            static let pt34: CGFloat = 34
            static let pt40: CGFloat = 40
            static let pt48: CGFloat = 48
            static let pt56: CGFloat = 56
        }

        enum Space {
            static let pt2: CGFloat = 2
            static let pt4: CGFloat = 4
            static let pt8: CGFloat = 8
            static let pt12: CGFloat = 12
            static let pt16: CGFloat = 16
            static let pt20: CGFloat = 20
            static let pt24: CGFloat = 24
            static let pt32: CGFloat = 32
            static let pt40: CGFloat = 40
        }

        enum Radius {
            static let sm: CGFloat = 8
            static let md: CGFloat = 12
            static let lg: CGFloat = 16
            static let xl: CGFloat = 20
            static let full: CGFloat = 999
        }
    }

    // MARK: - Colors (Semantic)

    enum Colors {
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color(.secondarySystemBackground)
        static let tertiaryBackground = Color(.tertiarySystemBackground)

        static let textPrimary = Color(.label)
        static let textSecondary = Color(.secondaryLabel)
        static let textTertiary = Color(.tertiaryLabel)

        static let fastingActive    = Primitive.Colors.green400
        static let fastingProgress  = Primitive.Colors.green600
        static let fastingTrack     = Color(.systemGray5)

        static let eatingWindow     = Primitive.Colors.orange400

        static let interactive      = Primitive.Colors.blue400
        static let interactivePressed = Primitive.Colors.blue600

        static let premium          = Primitive.Colors.purple400
        static let premiumDark      = Primitive.Colors.purple600

        static let destructive      = Primitive.Colors.red400
        static let warning          = Primitive.Colors.orange600

        // ── Glucose ──────────────────────────────────────────────────
        static let glucoseNormal    = Primitive.Colors.green400
        static let glucoseElevated  = Primitive.Colors.orange400
        static let glucoseHigh      = Primitive.Colors.red400
        static let glucoseLow       = Primitive.Colors.red400
        static let glucose           = Color(red: 0.0, green: 0.72, blue: 0.90)

        // ── Health ───────────────────────────────────────────────────
        static let health           = Primitive.Colors.red400

        static let cardBackground   = Color(.systemGray6)

        static let separator        = Color(.separator)
    }

    // MARK: - Spacing

    enum Spacing {
        static let xxs: CGFloat = Primitive.Space.pt2
        static let xs: CGFloat = Primitive.Space.pt4
        static let sm: CGFloat = Primitive.Space.pt8
        static let md: CGFloat = Primitive.Space.pt12
        static let lg: CGFloat = Primitive.Space.pt16
        static let xl: CGFloat = Primitive.Space.pt20
        static let xxl: CGFloat = Primitive.Space.pt24
        static let xxxl: CGFloat = Primitive.Space.pt32
        static let huge: CGFloat = Primitive.Space.pt40
    }

    // MARK: - Typography

    enum Typography {
        static let timerDisplay: Font = .system(
            size: Primitive.FontSize.pt48, weight: .bold, design: .rounded
        )
        static let timerLabel: Font = .system(
            size: Primitive.FontSize.pt14, weight: .medium, design: .rounded
        )
        static let headline: Font = .system(
            size: Primitive.FontSize.pt24, weight: .bold, design: .rounded
        )
        static let title: Font = .system(
            size: Primitive.FontSize.pt20, weight: .semibold, design: .rounded
        )
        static let subtitle: Font = .system(
            size: Primitive.FontSize.pt17, weight: .semibold, design: .default
        )
        static let body: Font = .system(
            size: Primitive.FontSize.pt15, weight: .regular, design: .default
        )
        static let caption: Font = .system(
            size: Primitive.FontSize.pt13, weight: .regular, design: .default
        )
        static let small: Font = .system(
            size: Primitive.FontSize.pt11, weight: .regular, design: .default
        )
        static let statNumber: Font = .system(
            size: Primitive.FontSize.pt34, weight: .bold, design: .rounded
        )
        static let buttonLabel: Font = .system(
            size: Primitive.FontSize.pt17, weight: .semibold, design: .rounded
        )
    }

    // MARK: - Radius

    enum Radius {
        static let card: CGFloat = Primitive.Radius.md
        static let button: CGFloat = Primitive.Radius.md
        static let badge: CGFloat = Primitive.Radius.sm
        static let sheet: CGFloat = Primitive.Radius.xl
        static let pill: CGFloat = Primitive.Radius.full
    }

    // MARK: - Layout

    enum Layout {
        static let minTouchTarget: CGFloat = 44
        static let circularProgressSize: CGFloat = 280
        static let circularProgressLineWidth: CGFloat = 12
        static let cardPadding: CGFloat = Spacing.lg
        static let screenPadding: CGFloat = Spacing.xl

        /// Negative margin to extend full-bleed elements (e.g. horizontal ScrollView)
        /// out of a screenPadding-constrained parent. Apply as `.padding(.horizontal, Layout.fullBleedInset)`
        /// on the ScrollView, and `.padding(.horizontal, Layout.screenPadding)` on inner content.
        static let fullBleedInset: CGFloat = -screenPadding
    }

    // MARK: - Component

    enum Component {

        enum TimerCircle {
            static var trackColor: Color { Colors.fastingTrack }
            static var activeColor: Color { Colors.fastingActive }
            static var completedColor: Color { Colors.fastingActive }
            static var eatingColor: Color { Colors.eatingWindow }
            static var lineWidth: CGFloat { Layout.circularProgressLineWidth }
            static var size: CGFloat { Layout.circularProgressSize }
        }

        enum StartButton {
            static var background: Color { Colors.fastingActive }
            static var foreground: Color { Primitive.Colors.white }
            static var cornerRadius: CGFloat { Radius.pill }
            static var height: CGFloat { 56 }
            static var font: Font { Typography.buttonLabel }
        }

        enum StopButton {
            static var background: Color { Colors.destructive }
            static var foreground: Color { Primitive.Colors.white }
            static var cornerRadius: CGFloat { Radius.pill }
            static var height: CGFloat { 56 }
            static var font: Font { Typography.buttonLabel }
        }

        enum PremiumBadge {
            static var background: Color { Colors.premium }
            static var foreground: Color { Primitive.Colors.white }
            static var cornerRadius: CGFloat { Radius.badge }
            static var font: Font { Typography.small }
        }

        enum PaywallButton {
            static var selectedBackground: Color { Colors.premium }
            static var unselectedBackground: Color { Colors.secondaryBackground }
            static var selectedForeground: Color { Primitive.Colors.white }
            static var unselectedForeground: Color { Colors.textPrimary }
            static var cornerRadius: CGFloat { Radius.card }
        }

        enum CalendarDay {
            static var completedColor: Color { Colors.fastingActive }
            static var incompleteColor: Color { Colors.eatingWindow }
            static var emptyColor: Color { Color.clear }
            static var todayBorderColor: Color { Colors.interactive }
            static var size: CGFloat { 32 }
        }

        enum StatCard {
            static var backgroundColor: Color { Colors.secondaryBackground }
            static var titleColor: Color { Colors.textSecondary }
            static var valueColor: Color { Colors.textPrimary }
            static var cornerRadius: CGFloat { Radius.card }
        }
    }

    // MARK: - Icon (SF Symbol constants)

    enum Icon {
        static let timer = "timer"
        static let history = "calendar"
        static let statistics = "chart.bar.fill"
        static let settings = "gearshape.fill"
        static let play = "play.fill"
        static let stop = "stop.fill"
        static let crown = "crown.fill"
        static let bell = "bell.fill"
        static let bellSlash = "bell.slash.fill"
        static let checkmark = "checkmark.circle.fill"
        static let xmark = "xmark.circle.fill"
        static let flame = "flame.fill"
        static let moon = "moon.fill"
        static let sun = "sun.max.fill"
        static let fork = "fork.knife"
        static let chevronRight = "chevron.right"
        static let star = "star.fill"
        static let lock = "lock.fill"
        static let restore = "arrow.clockwise"
        static let streak = "flame.fill"
        static let heart = "heart.fill"
        static let shield = "shield.checkered"
        static let appleWatch = "applewatch"
        static let liveActivity = "wave.3.right"
        static let noAccount = "person.slash.fill"
        static let noTracking = "eye.slash.fill"
        static let localStorage = "internaldrive.fill"
        static let noAds = "nosign"

        // Glucose
        static let glucose = "drop.fill"
        static let glucoseTrend = "chart.line.uptrend.xyaxis"
        static let dexcom = "sensor.fill"
        static let mealScore = "fork.knife.circle.fill"
        static let insights = "lightbulb.fill"
        static let verified = "checkmark.seal.fill"
        static let unverified = "xmark.seal"
        static let disconnect = "link.badge.plus"
    }
}
