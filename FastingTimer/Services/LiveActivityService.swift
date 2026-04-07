//
//  LiveActivityService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import ActivityKit
import Foundation
import os

@MainActor
@Observable
final class LiveActivityService: LiveActivityServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "LiveActivity")
    private var currentActivity: Activity<FastingActivityAttributes>?

    var isSupported: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// Whether a Live Activity is currently visible (not dismissed by user)
    var hasActiveActivity: Bool {
        currentActivity != nil
    }

    init() {
        // Reconnect to an existing Live Activity if the app was restarted
        // This only finds activities the system still holds — NOT dismissed ones
        reconnectExistingActivity()
    }

    // MARK: - Start

    func start(plan: FastingPlan, startDate: Date) {
        guard isSupported else {
            logger.warning("Live Activities not supported")
            return
        }

        // End ALL existing activities first to prevent zombies
        for existing in Activity<FastingActivityAttributes>.activities {
            Task { await existing.end(nil, dismissalPolicy: .immediate) }
        }
        currentActivity = nil

        let attributes = FastingActivityAttributes(
            planName: plan.displayName,
            startDate: startDate,
            targetDuration: plan.fastingDuration
        )

        let initialState = FastingActivityAttributes.ContentState(
            progress: 0,
            isCompleted: false,
            stageName: FastingStage.fed.title
        )

        let content = ActivityContent(state: initialState, staleDate: nil)

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            logger.info("Live Activity started for plan: \(plan.rawValue)")
        } catch {
            logger.error("Failed to start Live Activity: \(error.localizedDescription)")
        }
    }

    // MARK: - Update

    func update(progress: Double, isCompleted: Bool, stageName: String) {
        guard let activity = currentActivity else { return }

        let updatedState = FastingActivityAttributes.ContentState(
            progress: progress,
            isCompleted: isCompleted,
            stageName: stageName
        )

        let content = ActivityContent(state: updatedState, staleDate: nil)

        Task {
            await activity.update(content)
        }
    }

    // MARK: - Stop

    func stop() {
        // End ALL activities to prevent zombies when Task doesn't complete before suspension
        let allActivities = Activity<FastingActivityAttributes>.activities
        for activity in allActivities {
            let finalState = FastingActivityAttributes.ContentState(
                progress: 1.0,
                isCompleted: true,
                stageName: FastingStage.stage(for: 24).title
            )
            let content = ActivityContent(state: finalState, staleDate: nil)
            let activityLogger = self.logger
            Task.detached(priority: .userInitiated) {
                await activity.end(content, dismissalPolicy: .immediate)
                activityLogger.info("Live Activity ended: \(activity.id)")
            }
        }

        currentActivity = nil
        logger.info("Requested end for \(allActivities.count) Live Activities")
    }

    // MARK: - Reconnect

    /// Re-checks for existing Live Activities.
    /// Called from onForeground() to handle cases where Activity.activities
    /// was not yet populated at init time (e.g. after app restart).
    func reconnectIfNeeded() {
        guard currentActivity == nil else { return }
        reconnectExistingActivity()
    }

    // MARK: - Private

    /// Reconnects to a system-held Live Activity after app restart.
    /// Does NOT recreate dismissed activities — respects user's dismiss action.
    private func reconnectExistingActivity() {
        let activities = Activity<FastingActivityAttributes>.activities
        if let existing = activities.first(where: { $0.activityState == .active }) {
            currentActivity = existing
            logger.info("Reconnected to existing Live Activity")
        }
    }
}
