//
//  WatchConnectivityServiceTests.swift
//  FastingTimerTests
//
//  Tests WatchConnectivityService contract using mock protocol.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("WatchConnectivityService Tests")
@MainActor
struct WatchConnectivityServiceTests {

    @Test("Mock service tracks sendTimerState call")
    func sendTimerStateTracked() {
        let mock = MockWatchConnectivityService()
        mock.sendTimerState(
            isActive: true,
            planRawValue: "16:8",
            startDate: Date(),
            targetDuration: 16 * 3600,
            stageName: "Fat Burning"
        )
        #expect(mock.sendTimerStateCalled)
        #expect(mock.lastSentIsActive == true)
        #expect(mock.lastSentPlanRawValue == "16:8")
    }

    @Test("Pending action defaults to none")
    func defaultPendingAction() {
        let mock = MockWatchConnectivityService()
        #expect(mock.pendingAction == .none)
    }

    @Test("Setting pending action to start stores plan")
    func startAction() {
        let mock = MockWatchConnectivityService()
        mock.pendingAction = .start("18:6")
        #expect(mock.pendingAction == .start("18:6"))
    }

    @Test("Setting pending action to stop")
    func stopAction() {
        let mock = MockWatchConnectivityService()
        mock.pendingAction = .stop
        #expect(mock.pendingAction == .stop)
    }
}
