//
//  NotificationServiceTests.swift
//  FastingTimerTests
//
//  Tests NotificationService contract using mock protocol.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("NotificationService Tests")
@MainActor
struct NotificationServiceTests {

    @Test("Mock authorization request returns configured result")
    func authorizationRequest() async {
        let mock = MockNotificationService()
        mock.requestAuthorizationResult = true
        let result = await mock.requestAuthorization()
        #expect(result)
        #expect(mock.isAuthorized)
        #expect(mock.requestAuthorizationCalled)
    }

    @Test("Mock authorization denied")
    func authorizationDenied() async {
        let mock = MockNotificationService()
        mock.requestAuthorizationResult = false
        let result = await mock.requestAuthorization()
        #expect(!result)
        #expect(!mock.isAuthorized)
    }

    @Test("Schedule stores the date")
    func scheduleStoresDate() {
        let mock = MockNotificationService()
        let futureDate = Date().addingTimeInterval(3600)
        mock.scheduleFastingComplete(at: futureDate)
        #expect(mock.scheduledDate != nil)
        #expect(mock.scheduledDate == futureDate)
    }

    @Test("Cancel sets cancel flag")
    func cancelSetsFlag() {
        let mock = MockNotificationService()
        mock.cancelFastingNotification()
        #expect(mock.cancelCalled)
    }
}
