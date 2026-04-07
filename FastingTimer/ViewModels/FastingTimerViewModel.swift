//
//  FastingTimerViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import SwiftData
import WidgetKit
import os

@MainActor
@Observable
final class FastingTimerViewModel {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "TimerVM")

    // MARK: - State

    var selectedPlan: FastingPlan = .sixteen8
    var isFasting = false
    var fastingStartDate: Date?
    var showStopAlert = false

    // MARK: - Computed

    var elapsedTime: TimeInterval {
        guard let start = fastingStartDate else { return 0 }
        let actual = Date().timeIntervalSince(start)
        #if DEV_MODE
        return actual + DevConfiguration.shared.fastingTimeOffset
        #else
        return actual
        #endif
    }

    var remainingTime: TimeInterval {
        max(selectedPlan.fastingDuration - elapsedTime, 0)
    }

    var progress: Double {
        guard selectedPlan.fastingDuration > 0 else { return 0 }
        return min(elapsedTime / selectedPlan.fastingDuration, 1.0)
    }

    var isCompleted: Bool {
        isFasting && elapsedTime >= selectedPlan.fastingDuration
    }

    var elapsedFormatted: String {
        elapsedTime.formattedHMS
    }

    var remainingFormatted: String {
        remainingTime.formattedHMS
    }

    var estimatedEndDate: Date? {
        guard let start = fastingStartDate else { return nil }
        return start.addingTimeInterval(selectedPlan.fastingDuration)
    }

    var currentStage: FastingStage {
        FastingStage.stage(for: elapsedTime / 3600.0)
    }

    // MARK: - Dependencies

    private let notificationService: any NotificationServiceProtocol
    private let watchConnectivityService: any WatchConnectivityServiceProtocol
    private let liveActivityService: any LiveActivityServiceProtocol

    init(
        notificationService: any NotificationServiceProtocol,
        watchConnectivityService: any WatchConnectivityServiceProtocol,
        liveActivityService: any LiveActivityServiceProtocol
    ) {
        self.notificationService = notificationService
        self.watchConnectivityService = watchConnectivityService
        self.liveActivityService = liveActivityService
        loadSelectedPlan()
        restoreState()
        // Sync current state to Watch on app launch
        syncToWatch()
    }

    // MARK: - Actions

    func startFasting(modelContext: ModelContext) {
        let now = Date()
        fastingStartDate = now
        isFasting = true

        let record = FastingRecord(plan: selectedPlan, startDate: now)
        modelContext.insert(record)
        try? modelContext.save()

        saveState()
        scheduleNotification()
        reloadWidgets()
        syncToWatch()
        liveActivityService.start(plan: selectedPlan, startDate: now)

        HapticService.impact(.heavy)
        logger.info("Fasting started: \(self.selectedPlan.rawValue)")
    }

    func stopFasting(modelContext: ModelContext) {
        guard isFasting else {
            logger.warning("[stopFasting] guard failed — isFasting is already false")
            return
        }

        let completed = isCompleted
        let effectiveElapsed = elapsedTime

        // Calculate effective end date that reflects dev offset (if any).
        // In production, start + elapsed == now (no offset), so no clamping needed.
        // In dev mode, offset makes elapsed > wall-clock time — clamping would zero out duration.
        let effectiveEndDate: Date
        if let start = fastingStartDate {
            effectiveEndDate = start.addingTimeInterval(effectiveElapsed)
        } else {
            effectiveEndDate = Date()
        }

        // Update the active record
        let descriptor = FetchDescriptor<FastingRecord>(
            predicate: #Predicate { $0.endDate == nil },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )

        if let activeRecord = try? modelContext.fetch(descriptor).first {
            activeRecord.endDate = effectiveEndDate
            activeRecord.isCompleted = completed
            logger.info("Record updated: duration=\(effectiveElapsed.formattedHMS), completed=\(completed)")
        } else {
            logger.warning("[stopFasting] No active record found (endDate == nil)")
        }
        try? modelContext.save()

        isFasting = false
        fastingStartDate = nil

        saveState()
        // Ensure App Group UserDefaults flushes to disk
        SharedConstants.appGroupDefaults?.synchronize()

        notificationService.cancelFastingNotification()
        reloadWidgets()
        syncToWatch()
        liveActivityService.stop()

        HapticService.notification(.success)
        logger.info("Fasting stopped")
    }

    func selectPlan(_ plan: FastingPlan) {
        selectedPlan = plan
        UserDefaults.standard.set(plan.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)
        syncToWatch()
        logger.info("Plan selected: \(plan.rawValue)")
    }

    /// Called when app returns to foreground — re-syncs timer from persisted startDate.
    func onForeground() {
        restoreState()
        syncToWatch()
        reloadWidgets()

        // Reconnect to existing Live Activity (if system still holds it)
        // Does NOT recreate dismissed activities — respects user dismiss
        liveActivityService.reconnectIfNeeded()
        if isFasting, liveActivityService.hasActiveActivity {
            liveActivityService.update(
                progress: progress,
                isCompleted: isCompleted,
                stageName: currentStage.title
            )
        }

        logger.info("Foreground: elapsed=\(self.elapsedTime.formattedHMS), fasting=\(self.isFasting)")
    }

    /// Checks if fasting completed while app was in background.
    func checkAutoComplete(modelContext: ModelContext) {
        guard isFasting, isCompleted else { return }
        logger.info("Fasting goal reached in background")
    }

    // MARK: - Watch Connectivity

    func handleWatchAction(_ action: WatchAction, modelContext: ModelContext) {
        logger.info("[handleWatchAction] action=\(String(describing: action)), isFasting=\(self.isFasting)")
        switch action {
        case .start(let planRawValue):
            guard let plan = FastingPlan(rawValue: planRawValue) else { return }
            selectPlan(plan)
            startFasting(modelContext: modelContext)
        case .stop:
            stopFasting(modelContext: modelContext)
        case .none:
            break
        }
    }

    func syncToWatch() {
        watchConnectivityService.sendTimerState(
            isActive: isFasting,
            planRawValue: selectedPlan.rawValue,
            startDate: fastingStartDate,
            targetDuration: selectedPlan.fastingDuration,
            stageName: currentStage.title
        )
    }

    // MARK: - State Persistence

    func restoreState() {
        let state = FastingState.load()
        if state.isActive, let startDate = state.startDate {
            isFasting = true
            fastingStartDate = startDate
            if let plan = FastingPlan(rawValue: state.planRawValue) {
                selectedPlan = plan
            }
            logger.info("State restored: fasting since \(startDate)")
        } else {
            isFasting = false
            fastingStartDate = nil
            logger.info("State restored: not fasting")
        }
    }

    private func saveState() {
        let state = FastingState(
            isActive: isFasting,
            planRawValue: selectedPlan.rawValue,
            startDate: fastingStartDate,
            targetDuration: selectedPlan.fastingDuration
        )
        state.save()
    }

    private func loadSelectedPlan() {
        if let rawValue = UserDefaults.standard.string(forKey: AppInfo.UserDefaultsKey.selectedPlan),
           let plan = FastingPlan(rawValue: rawValue) {
            selectedPlan = plan
        }
    }

    private func scheduleNotification() {
        guard let endDate = estimatedEndDate else { return }
        notificationService.scheduleFastingComplete(at: endDate)
    }

    private func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
