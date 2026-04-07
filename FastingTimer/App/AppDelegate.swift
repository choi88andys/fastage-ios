//
//  AppDelegate.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import UIKit
import UserNotifications
import os

private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "AppDelegate")

@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate, @preconcurrency UNUserNotificationCenterDelegate {
    // nonisolated(unsafe): MetricKitService manages its own thread safety via MXMetricManager
    nonisolated(unsafe) private var metricKitService: MetricKitService?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        metricKitService = MetricKitService()
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        logger.info("Notification tapped: \(response.notification.request.identifier)")
        completionHandler()
    }
}
