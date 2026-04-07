//
//  HomeWidgetView.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WidgetKit
import SwiftUI

struct HomeWidget: Widget {
    let kind = "HomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HomeWidgetProvider()) { entry in
            HomeWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Fastage")
        .description(String(localized: "widgetDescription", defaultValue: "Track your fasting progress"))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct HomeWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: HomeWidgetEntry

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    // MARK: - Small Widget

    private var smallView: some View {
        VStack {
            Spacer(minLength: 0)
            if entry.state.isActive, let startDate = entry.state.startDate {
                smallActiveView(startDate: startDate)
            } else {
                smallInactiveView
            }
            Spacer(minLength: 0)
        }
    }

    private func smallActiveView(startDate: Date) -> some View {
        let snapshotProgress = min(
            entry.date.timeIntervalSince(startDate) / max(entry.state.targetDuration, 1),
            1.0
        )
        let stage = fastingStage(for: entry.date.timeIntervalSince(startDate) / 3600.0)

        return VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(WidgetDS.Colors.track, lineWidth: WidgetDS.Ring.smallLineWidth)

                Circle()
                    .trim(from: 0, to: snapshotProgress)
                    .stroke(
                        snapshotProgress >= 1.0 ? WidgetDS.Colors.completed : WidgetDS.Colors.progress,
                        style: StrokeStyle(lineWidth: WidgetDS.Ring.smallLineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                Text(timerInterval: startDate...startDate.addingTimeInterval(entry.state.targetDuration),
                     countsDown: false)
                    .font(WidgetDS.Typography.ringTimer)
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .foregroundStyle(snapshotProgress >= 1.0 ? WidgetDS.Colors.completed : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(WidgetDS.Layout.timerMinScale)
            }
            .frame(width: WidgetDS.Ring.smallSize, height: WidgetDS.Ring.smallSize)

            Text(stage)
                .font(WidgetDS.Typography.stageName)
                .foregroundStyle(WidgetDS.Colors.stageName)
                .lineLimit(1)
        }
    }

    private var smallInactiveView: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(WidgetDS.Colors.track, lineWidth: WidgetDS.Ring.smallLineWidth)

                Image(systemName: "moon.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(WidgetDS.Colors.active)
            }
            .frame(width: 70, height: 70)

            VStack(spacing: 2) {
                Text("Fastage")
                    .font(WidgetDS.Typography.detail)
                Text(String(localized: "readyToStart", defaultValue: "Ready to start"))
                    .font(WidgetDS.Typography.planName)
                    .foregroundStyle(WidgetDS.Colors.textSecondary)
            }
        }
    }

    // MARK: - Medium Widget

    private var mediumView: some View {
        VStack {
            Spacer(minLength: 0)
            if entry.state.isActive, let startDate = entry.state.startDate {
                mediumActiveView(startDate: startDate)
            } else {
                mediumInactiveView
            }
            Spacer(minLength: 0)
        }
    }

    private func mediumActiveView(startDate: Date) -> some View {
        let elapsed = entry.date.timeIntervalSince(startDate)
        let snapshotProgress = min(elapsed / max(entry.state.targetDuration, 1), 1.0)
        let stage = fastingStage(for: elapsed / 3600.0)
        let remaining = max(entry.state.targetDuration - elapsed, 0)

        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(WidgetDS.Colors.track, lineWidth: WidgetDS.Ring.mediumLineWidth)

                Circle()
                    .trim(from: 0, to: snapshotProgress)
                    .stroke(
                        snapshotProgress >= 1.0 ? WidgetDS.Colors.completed : WidgetDS.Colors.progress,
                        style: StrokeStyle(lineWidth: WidgetDS.Ring.mediumLineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 1) {
                    Text(timerInterval: startDate...startDate.addingTimeInterval(entry.state.targetDuration),
                         countsDown: false)
                        .font(WidgetDS.Typography.mediumTimer)
                        .monospacedDigit()
                        .multilineTextAlignment(.center)
                        .foregroundStyle(snapshotProgress >= 1.0 ? WidgetDS.Colors.completed : .primary)
                        .lineLimit(1)
                        .minimumScaleFactor(WidgetDS.Layout.timerMinScale)

                    Text("\(Int(snapshotProgress * 100))%")
                        .font(WidgetDS.Typography.ringPercent)
                        .foregroundStyle(WidgetDS.Colors.textSecondary)
                }
                .frame(
                    width: WidgetDS.Ring.mediumSize - WidgetDS.Ring.mediumLineWidth * 2,
                    height: WidgetDS.Ring.mediumSize - WidgetDS.Ring.mediumLineWidth * 2
                )
            }
            .frame(width: WidgetDS.Ring.mediumSize, height: WidgetDS.Ring.mediumSize)

            VStack(spacing: 5) {
                HStack(spacing: 4) {
                    Image(systemName: stageIcon(for: elapsed / 3600.0))
                        .font(.caption2)
                        .foregroundStyle(WidgetDS.Colors.stageName)
                    Text(stage)
                        .font(WidgetDS.Typography.detailSmall)
                        .foregroundStyle(WidgetDS.Colors.stageName)
                }

                if remaining > 0 {
                    Text("\(formatDuration(remaining)) \(String(localized: "remaining", defaultValue: "remaining"))")
                        .font(.caption2)
                        .foregroundStyle(WidgetDS.Colors.textSecondary)
                } else {
                    Text(String(localized: "goalReached", defaultValue: "Goal reached!"))
                        .font(.caption2)
                        .foregroundStyle(WidgetDS.Colors.completed)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 4)
    }

    private var mediumInactiveView: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(WidgetDS.Colors.track, lineWidth: WidgetDS.Ring.smallLineWidth)

                Image(systemName: "moon.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(WidgetDS.Colors.active)
            }
            .frame(width: 70, height: 70)

            VStack(alignment: .leading, spacing: 5) {
                Text("Fastage")
                    .font(.system(.headline, design: .rounded, weight: .bold))

                Text(String(localized: "readyToStartFasting", defaultValue: "Ready to start fasting"))
                    .font(.subheadline)
                    .foregroundStyle(WidgetDS.Colors.textSecondary)

                Text(String(localized: "tapToOpen", defaultValue: "Tap to open app"))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Helpers

    private func fastingStage(for hours: Double) -> String {
        switch hours {
        case ..<4: return String(localized: "stageFed", defaultValue: "Fed State")
        case 4..<8: return String(localized: "stageEarlyFasting", defaultValue: "Early Fasting")
        case 8..<12: return String(localized: "stageFatBurning", defaultValue: "Fat Burning")
        case 12..<14: return String(localized: "stageKetosis", defaultValue: "Ketosis")
        case 14..<18: return String(localized: "stageDeepKetosis", defaultValue: "Deep Ketosis")
        case 18..<24: return String(localized: "stageAutophagy", defaultValue: "Autophagy")
        default: return String(localized: "stageDeepAutophagy", defaultValue: "Deep Autophagy")
        }
    }

    private func stageIcon(for hours: Double) -> String {
        switch hours {
        case ..<4: return "fork.knife"
        case 4..<8: return "moon.fill"
        case 8..<12: return "flame.fill"
        case 12..<14: return "bolt.fill"
        case 14..<18: return "bolt.fill"
        case 18..<24: return "sparkles"
        default: return "star.fill"
        }
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

// MARK: - Previews

// Timer text lengths: "M:SS" → "MM:SS" → "H:MM:SS" → "HH:MM:SS"
// Stage text lengths: "케토시스"(shortest) → "깊은 자가포식"(longest)

#Preview("Small - 1min", as: .systemSmall) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-65),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Small - 45min", as: .systemSmall) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-2700),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Small - 5h", as: .systemSmall) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-18000),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Small - 20h", as: .systemSmall) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "23:1",
                            startDate: Date().addingTimeInterval(-72000),
                            targetDuration: 23 * 3600)
    )
}

#Preview("Medium - 1min", as: .systemMedium) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-65),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Medium - 45min", as: .systemMedium) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-2700),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Medium - 5h", as: .systemMedium) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "16:8",
                            startDate: Date().addingTimeInterval(-18000),
                            targetDuration: 16 * 3600)
    )
}

#Preview("Medium - 20h", as: .systemMedium) {
    HomeWidget()
} timeline: {
    HomeWidgetEntry(
        date: .now,
        state: FastingState(isActive: true, planRawValue: "23:1",
                            startDate: Date().addingTimeInterval(-72000),
                            targetDuration: 23 * 3600)
    )
}
