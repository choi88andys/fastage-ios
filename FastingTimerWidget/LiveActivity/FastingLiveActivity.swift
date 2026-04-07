//
//  FastingLiveActivity.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct FastingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FastingActivityAttributes.self) { context in
            // Lock Screen / Banner UI
            lockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.planName, systemImage: "timer")
                        .font(.caption)
                        .foregroundStyle(.green)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.stageName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        // Progress bar
                        ProgressView(value: context.state.progress)
                            .tint(context.state.isCompleted ? .green : .orange)
                            .scaleEffect(y: 2)

                        HStack {
                            // Timer counting up from start
                            Text(context.attributes.startDate, style: .timer)
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .monospacedDigit()

                            Spacer()

                            if context.state.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .font(.title3)
                            } else {
                                // Target time
                                Text(formatDuration(context.attributes.targetDuration))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(.green)
            } compactTrailing: {
                Text(context.attributes.startDate, style: .timer)
                    .monospacedDigit()
                    .font(.caption)
                    .frame(width: 50)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(.green)
            }
        }
    }

    // MARK: - Lock Screen View

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<FastingActivityAttributes>) -> some View {
        HStack(spacing: 16) {
            // Left: Timer
            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.planName)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(context.attributes.startDate, style: .timer)
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(context.state.isCompleted ? .green : .primary)
            }

            Spacer()

            // Right: Stage + Progress
            VStack(alignment: .trailing, spacing: 4) {
                Text(context.state.stageName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Gauge(value: context.state.progress) {
                    EmptyView()
                }
                .gaugeStyle(.accessoryCircular)
                .tint(context.state.isCompleted ? .green : .orange)
                .scaleEffect(0.7)
            }
        }
        .padding(16)
        .activityBackgroundTint(.black.opacity(0.7))
    }

    // MARK: - Helpers

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        return "\(hours)h"
    }
}
