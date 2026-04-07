//
//  LockScreenWidgetView.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WidgetKit
import SwiftUI

struct LockScreenWidget: Widget {
    let kind = "LockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LockScreenWidgetProvider()) { entry in
            LockScreenWidgetView(entry: entry)
                .containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Fastage")
        .description(String(localized: "lockScreenWidgetDescription", defaultValue: "Quick glance at your fasting progress"))
        .supportedFamilies([.accessoryCircular, .accessoryInline, .accessoryRectangular])
    }
}

struct LockScreenWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: LockScreenWidgetEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryInline:
            inlineView
        case .accessoryRectangular:
            rectangularView
        default:
            Text("—")
        }
    }

    private var circularView: some View {
        Group {
            if entry.state.isActive, let startDate = entry.state.startDate {
                let progress = min(
                    entry.date.timeIntervalSince(startDate) / max(entry.state.targetDuration, 1),
                    1.0
                )
                Gauge(value: progress) {
                    Image(systemName: progress >= 1.0 ? "checkmark" : "moon.fill")
                }
                .gaugeStyle(.accessoryCircular)
            } else {
                Gauge(value: 0) {
                    Image(systemName: "moon.fill")
                }
                .gaugeStyle(.accessoryCircular)
            }
        }
    }

    private var inlineView: some View {
        Group {
            if entry.state.isActive, let startDate = entry.state.startDate {
                HStack(spacing: 4) {
                    Image(systemName: "moon.fill")
                    Text(startDate, style: .timer)
                    Text("· \(entry.state.planRawValue)")
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "moon.fill")
                    Text(String(localized: "fastageReady", defaultValue: "Fastage · Ready"))
                }
            }
        }
    }

    private var rectangularView: some View {
        Group {
            if entry.state.isActive, let startDate = entry.state.startDate {
                let elapsed = entry.date.timeIntervalSince(startDate)
                let progress = min(elapsed / max(entry.state.targetDuration, 1), 1.0)
                let stage = fastingStage(for: elapsed / 3600.0)

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("Fasting \(entry.state.planRawValue)")
                            .font(.caption)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(stage)
                            .font(.caption2)
                    }
                    Text(startDate, style: .timer)
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .monospacedDigit()
                    ProgressView(value: progress)
                        .tint(progress >= 1.0 ? .green : .orange)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "moon.fill")
                        Text("Fastage")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    Text(String(localized: "readyToStart", defaultValue: "Ready to start"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func fastingStage(for hours: Double) -> String {
        switch hours {
        case ..<4: return String(localized: "stageFedShort", defaultValue: "Fed")
        case 4..<8: return String(localized: "stageEarlyShort", defaultValue: "Early")
        case 8..<12: return String(localized: "stageBurningShort", defaultValue: "Burning")
        case 12..<14: return String(localized: "stageKetosisShort", defaultValue: "Ketosis")
        case 14..<18: return String(localized: "stageDeepShort", defaultValue: "Deep")
        case 18..<24: return String(localized: "stageAutophagyShort", defaultValue: "Autophagy")
        default: return String(localized: "stageDeepAutoShort", defaultValue: "Deep Auto")
        }
    }
}
