//
//  NotificationService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import UserNotifications
import os

@MainActor
@Observable
final class NotificationService: NotificationServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "NotificationService")

    var isAuthorized = false

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            logger.info("Notification authorization: \(granted)")
            return granted
        } catch {
            logger.error("Notification authorization error: \(error.localizedDescription)")
            return false
        }
    }

    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    func scheduleFastingComplete(at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = Strings.fastingCompleteNotificationTitle
        content.body = Strings.fastingCompleteNotificationBody
        content.sound = .default

        let timeInterval = date.timeIntervalSinceNow
        guard timeInterval > 0 else { return }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: timeInterval,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "fastingComplete",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error {
                self?.logger.error("Failed to schedule notification: \(error.localizedDescription)")
            } else {
                self?.logger.info("Fasting complete notification scheduled for \(date)")
            }
        }
    }

    func cancelFastingNotification() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["fastingComplete"])
        logger.info("Fasting notification cancelled")
    }
}
