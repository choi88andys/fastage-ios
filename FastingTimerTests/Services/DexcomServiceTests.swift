//
//  DexcomServiceTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("DexcomService Tests")
@MainActor
struct DexcomServiceTests {

    init() {
        KeychainService.deleteAll()
    }

    @Test("Initial state: not connected when no token in Keychain")
    func initialDisconnected() {
        let service = DexcomService(useSandbox: true)
        #expect(!service.isConnected)
        #expect(!service.isLoading)
        #expect(service.lastError == nil)
    }

    @Test("Disconnect clears state")
    func disconnect() {
        let service = DexcomService(useSandbox: true)
        service.disconnect()
        #expect(!service.isConnected)
    }

    @Test("DexcomError has localized descriptions")
    func errorDescriptions() {
        #expect(DexcomError.notAuthenticated.errorDescription != nil)
        #expect(DexcomError.rateLimited.errorDescription != nil)
        #expect(DexcomError.httpError(500).errorDescription?.contains("500") == true)
        #expect(DexcomError.authFailed("test").errorDescription?.contains("test") == true)
        #expect(DexcomError.invalidURL.errorDescription != nil)
        #expect(DexcomError.invalidResponse.errorDescription != nil)
    }

    @Test("All DexcomError cases are distinct")
    func errorCases() {
        let errors: [DexcomError] = [
            .invalidURL, .notAuthenticated, .invalidResponse,
            .httpError(400), .rateLimited, .authFailed("x")
        ]
        let descriptions = errors.compactMap(\.errorDescription)
        #expect(descriptions.count == errors.count)
    }
}
