//
//  WatchConnectivityService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

#if os(iOS)
import WatchConnectivity
import os

@MainActor
@Observable
final class WatchConnectivityService: NSObject, WatchConnectivityServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "WatchConnectivity")
    private nonisolated let session: WCSession?

    var isReachable = false
    var pendingAction: WatchAction = .none

    /// Notification posted from WCSession delegate (background thread) to trigger
    /// SwiftUI updates reliably. @Observable + Task { @MainActor in } does NOT
    /// trigger .onChange in SwiftUI when called from nonisolated delegate methods.
    static let actionNotification = Notification.Name("WatchConnectivityAction")

    override init() {
        if WCSession.isSupported() {
            session = WCSession.default
        } else {
            session = nil
        }
        super.init()
        guard let session else {
            logger.info("WCSession not supported on this device")
            return
        }
        session.delegate = self
        session.activate()
    }

    // MARK: - Send State to Watch

    func sendTimerState(
        isActive: Bool,
        planRawValue: String,
        startDate: Date?,
        targetDuration: TimeInterval,
        stageName: String
    ) {
        guard let session, session.activationState == .activated else { return }

        var context: [String: Any] = [
            "isActive": isActive,
            "planRawValue": planRawValue,
            "targetDuration": targetDuration,
            "stageName": stageName
        ]
        if let startDate {
            context["startDate"] = startDate.timeIntervalSince1970
        }

        do {
            try session.updateApplicationContext(context)
            logger.info("Sent timer state to watch: active=\(isActive)")
        } catch {
            logger.error("Failed to send context: \(error.localizedDescription)")
        }
    }
}

extension WatchConnectivityService: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleIncomingMessage(message)
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        handleIncomingMessage(message)
        replyHandler(["received": true])
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        handleIncomingMessage(userInfo)
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.isReachable = reachable }
    }

    nonisolated private func handleIncomingMessage(_ message: [String: Any]) {
        guard let action = message["action"] as? String else { return }
        // Post notification on main thread — NotificationCenter + .onReceive
        // is the only reliable way to trigger SwiftUI updates from WCSession delegates.
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: WatchConnectivityService.actionNotification,
                object: nil,
                userInfo: ["action": action, "planRawValue": message["planRawValue"] as? String ?? "16:8"]
            )
        }
    }
}
#endif
