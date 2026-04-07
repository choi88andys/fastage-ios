//
//  LiveActivityServiceTests.swift
//  FastingTimerTests
//
//  Tests LiveActivityService logic using mock protocol.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("LiveActivityService Tests")
@MainActor
struct LiveActivityServiceTests {

    @Test("Mock service tracks start call")
    func startTracked() {
        let mock = MockLiveActivityService()
        mock.start(plan: .sixteen8, startDate: Date())
        #expect(mock.startCalled)
        #expect(mock.startPlan == .sixteen8)
        #expect(mock.hasActiveActivity)
    }

    @Test("Mock service tracks stop call")
    func stopTracked() {
        let mock = MockLiveActivityService()
        mock.start(plan: .sixteen8, startDate: Date())
        mock.stop()
        #expect(mock.stopCalled)
        #expect(!mock.hasActiveActivity)
    }

    @Test("Mock service tracks update call")
    func updateTracked() {
        let mock = MockLiveActivityService()
        mock.start(plan: .sixteen8, startDate: Date())
        mock.update(progress: 0.5, isCompleted: false, stageName: "Ketosis")
        #expect(mock.updateCalled)
    }

    @Test("Stop without start does not crash")
    func stopWithoutStart() {
        let mock = MockLiveActivityService()
        mock.stop()
        #expect(mock.stopCalled)
        #expect(!mock.hasActiveActivity)
    }
}
