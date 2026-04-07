//
//  WatchSessionService.swift
//  FastingTimerWatch
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WatchConnectivity
import os

@MainActor
@Observable
final class WatchSessionService: NSObject {
    private let logger = Logger(subsystem: "com.andygile.fastingtimer.watch", category: "WatchSession")
    private nonisolated let session: WCSession?

    var isActive = false
    var planRawValue = "16:8"
    var startDate: Date?
    var targetDuration: TimeInterval = 0
    var stageName = ""

    // UI state
    var isSessionActivated = false
    var showStopConfirmation = false
    var showConnectionError = false

    var elapsedTime: TimeInterval {
        guard let start = startDate else { return 0 }
        return Date().timeIntervalSince(start)
    }

    var remainingTime: TimeInterval {
        max(targetDuration - elapsedTime, 0)
    }

    var progress: Double {
        guard targetDuration > 0 else { return 0 }
        return min(elapsedTime / targetDuration, 1.0)
    }

    var isCompleted: Bool {
        isActive && elapsedTime >= targetDuration
    }

    var elapsedFormatted: String {
        formatHMS(elapsedTime)
    }

    var remainingFormatted: String {
        formatHMS(remainingTime)
    }

    override init() {
        if WCSession.isSupported() {
            session = WCSession.default
        } else {
            session = nil
        }
        super.init()
        guard let session else {
            logger.warning("WCSession not supported")
            return
        }
        session.delegate = self
        session.activate()
    }

    // MARK: - Send Commands to iPhone

    func sendStart(planRawValue: String) {
        guard let session, session.activationState == .activated else {
            logger.warning("WCSession not activated yet")
            showConnectionError = true
            return
        }
        guard session.isReachable else {
            logger.warning("iPhone not reachable")
            showConnectionError = true
            return
        }

        // Optimistic UI update — show timer immediately on watch
        isActive = true
        startDate = Date()
        self.planRawValue = planRawValue

        session.sendMessage(
            ["action": "start", "planRawValue": planRawValue],
            replyHandler: { [weak self] _ in
                Task { @MainActor in self?.logger.info("iPhone confirmed start") }
            }
        ) { [weak self] error in
            Task { @MainActor in
                self?.logger.error("sendStart failed: \(error.localizedDescription)")
                self?.isActive = false
                self?.startDate = nil
                self?.showConnectionError = true
            }
        }
    }

    func sendStop() {
        guard let session, session.activationState == .activated else {
            logger.warning("WCSession not activated yet")
            return
        }

        if session.isReachable {
            session.sendMessage(
                ["action": "stop"],
                replyHandler: { [weak self] _ in
                    Task { @MainActor in self?.logger.info("iPhone confirmed stop") }
                }
            ) { [weak self] error in
                Task { @MainActor in
                    self?.logger.error("sendStop failed: \(error.localizedDescription)")
                }
            }
        } else {
            session.transferUserInfo(["action": "stop"])
        }

        // Optimistic UI update on watch
        isActive = false
        startDate = nil
    }

    // MARK: - Private

    private nonisolated func formatHMS(_ interval: TimeInterval) -> String {
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        let s = Int(interval) % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

extension WatchSessionService: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let context = session.receivedApplicationContext
        let activated = activationState == .activated
        Task { @MainActor in
            self.isSessionActivated = activated
            self.processContext(context)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        Task { @MainActor in
            self.processContext(applicationContext)
        }
    }

    private func processContext(_ context: [String: Any]) {
        isActive = context["isActive"] as? Bool ?? false
        planRawValue = context["planRawValue"] as? String ?? "16:8"
        targetDuration = context["targetDuration"] as? TimeInterval ?? 0
        stageName = context["stageName"] as? String ?? ""
        if let ts = context["startDate"] as? TimeInterval {
            startDate = Date(timeIntervalSince1970: ts)
        } else {
            startDate = nil
        }
        logger.info("Context received: active=\(self.isActive), plan=\(self.planRawValue)")
    }
}
