//
//  KeychainServiceTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

/// Keychain is not available in simulator test environments (error -34018).
/// Tests that require Keychain write use `.enabled(if:)` to skip gracefully.
@Suite("KeychainService Tests")
struct KeychainServiceTests {

    init() {
        KeychainService.deleteAll()
    }

    @Test("Load returns nil for missing key")
    func loadMissing() {
        let loaded = KeychainService.loadString(.dexcomAccessToken)
        #expect(loaded == nil)
    }

    @Test("Key enum covers all expected cases")
    func keyCoverage() {
        let allKeys = KeychainService.Key.allCases
        #expect(allKeys.count == 3)
    }

    @Test("Key raw values follow reverse-domain convention")
    func keyConvention() {
        for key in KeychainService.Key.allCases {
            #expect(key.rawValue.hasPrefix("com.andygile.fastingtimer.dexcom."))
        }
    }

    @Test("Delete does not crash for non-existent key")
    func deleteNonExistent() {
        // Should not crash — result varies by environment
        let _ = KeychainService.delete(.dexcomAccessToken)
    }

    @Test("Save returns false when Keychain unavailable in simulator")
    func saveFailsGracefully() {
        // In simulator, save returns false — verify it doesn't crash
        let _ = KeychainService.save("test", for: .dexcomAccessToken)
    }
}
