//
//  WatchTimerView.swift
//  FastingTimerWatch
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct WatchTimerView: View {
    @Bindable var sessionService: WatchSessionService

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                if sessionService.isActive {
                    activeTimerView
                } else {
                    inactiveView
                }
            }
            .navigationTitle("Fastage")
            .navigationBarTitleDisplayMode(.inline)
            .alert(
                String(localized: "stopFastingAlertTitle", defaultValue: "Stop Fasting?"),
                isPresented: $sessionService.showStopConfirmation
            ) {
                Button(String(localized: "stopFasting", defaultValue: "Stop"), role: .destructive) {
                    sessionService.sendStop()
                }
                Button(String(localized: "cancel", defaultValue: "Cancel"), role: .cancel) { }
            } message: {
                Text(String(localized: "stopFastingAlertMessage", defaultValue: "Your fasting progress will be saved."))
            }
            .alert(
                String(localized: "watchConnectionError", defaultValue: "iPhone Not Connected"),
                isPresented: $sessionService.showConnectionError
            ) {
                Button(String(localized: "ok", defaultValue: "OK"), role: .cancel) { }
            } message: {
                Text(String(localized: "watchConnectionErrorMessage", defaultValue: "Open the Fastage app on your iPhone to sync."))
            }
        }
    }

    // MARK: - Active Timer

    private var activeTimerView: some View {
        TimelineView(.animation(minimumInterval: 1.0)) { _ in
            VStack(spacing: 6) {
                // Plan name
                Text(sessionService.planRawValue)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                // Circular progress
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 6)

                    Circle()
                        .trim(from: 0, to: sessionService.progress)
                        .stroke(
                            sessionService.isCompleted ? Color.green : Color.orange,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.3), value: sessionService.progress)

                    VStack(spacing: 2) {
                        Text(
                            sessionService.isCompleted
                                ? String(localized: "fastingComplete", defaultValue: "Done!")
                                : sessionService.elapsedFormatted
                        )
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .monospacedDigit()

                        if !sessionService.isCompleted {
                            Text(sessionService.remainingFormatted)
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(width: 110, height: 110)

                // Stage name
                Text(sessionService.stageName)
                    .font(.caption2)
                    .foregroundStyle(Color.green)

                // Stop button
                Button(role: .destructive) {
                    sessionService.showStopConfirmation = true
                } label: {
                    Label(String(localized: "stopFasting", defaultValue: "Stop"), systemImage: "stop.fill")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
    }

    // MARK: - Inactive

    private var inactiveView: some View {
        VStack(spacing: 12) {
            Image(systemName: "moon.fill")
                .font(.title)
                .foregroundStyle(.green)

            Text(sessionService.planRawValue)
                .font(.title3)
                .fontWeight(.bold)
                .fontDesign(.rounded)

            Text(String(localized: "readyToFast", defaultValue: "Ready to fast"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Button {
                sessionService.sendStart(planRawValue: sessionService.planRawValue)
            } label: {
                Label(String(localized: "startFasting", defaultValue: "Start"), systemImage: "play.fill")
                    .font(.caption)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }
}
