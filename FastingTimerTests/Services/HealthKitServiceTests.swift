//
//  HealthKitServiceTests.swift
//  FastingTimerTests
//
//  Tests HealthKitService contract using mock protocol.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("HealthKitService Tests")
@MainActor
struct HealthKitServiceTests {

    @Test("Mock authorization returns configured result")
    func authorization() async {
        let mock = MockHealthKitService()
        mock.requestAuthorizationResult = true
        let result = await mock.requestAuthorization()
        #expect(result)
        #expect(mock.isAuthorized)
    }

    @Test("Mock authorization denied")
    func authorizationDenied() async {
        let mock = MockHealthKitService()
        mock.requestAuthorizationResult = false
        let result = await mock.requestAuthorization()
        #expect(!result)
        #expect(!mock.isAuthorized)
    }

    @Test("Mock save weight tracks call")
    func saveWeight() async {
        let mock = MockHealthKitService()
        mock.isAuthorized = true
        let result = await mock.saveWeight(75.0)
        #expect(result)
        #expect(mock.saveWeightCalled)
    }

    @Test("Mock connectAndFetch calls both auth and fetch")
    func connectAndFetch() async {
        let mock = MockHealthKitService()
        mock.requestAuthorizationResult = true
        await mock.connectAndFetch()
        #expect(mock.requestAuthorizationCalled)
        #expect(mock.fetchWeightDataCalled)
    }

    @Test("Mock connectAndFetch skips fetch when auth denied")
    func connectAndFetchDenied() async {
        let mock = MockHealthKitService()
        mock.requestAuthorizationResult = false
        await mock.connectAndFetch()
        #expect(mock.requestAuthorizationCalled)
        #expect(!mock.fetchWeightDataCalled)
    }
}
