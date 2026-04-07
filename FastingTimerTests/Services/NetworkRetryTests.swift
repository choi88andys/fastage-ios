//
//  NetworkRetryTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("NetworkRetry Tests")
struct NetworkRetryTests {

    enum TestError: Error {
        case transient
        case permanent
    }

    @Test("Succeeds on first attempt without retry")
    func succeedsFirstAttempt() async throws {
        var attempts = 0
        let result = try await withRetry {
            attempts += 1
            return "success"
        }
        #expect(result == "success")
        #expect(attempts == 1)
    }

    @Test("Retries on transient failure then succeeds")
    func retriesAndSucceeds() async throws {
        var attempts = 0
        let result: String = try await withRetry(
            maxAttempts: 3,
            initialDelay: 0.01
        ) {
            attempts += 1
            if attempts < 3 {
                throw TestError.transient
            }
            return "recovered"
        }
        #expect(result == "recovered")
        #expect(attempts == 3)
    }

    @Test("Throws after max attempts exhausted")
    func throwsAfterExhausted() async {
        var attempts = 0
        do {
            let _: String = try await withRetry(
                maxAttempts: 2,
                initialDelay: 0.01
            ) {
                attempts += 1
                throw TestError.transient
            }
            Issue.record("Should have thrown")
        } catch {
            #expect(attempts == 2)
        }
    }

    @Test("Stops retrying when shouldRetry returns false")
    func stopsOnNonRetryable() async {
        var attempts = 0
        do {
            let _: String = try await withRetry(
                maxAttempts: 5,
                initialDelay: 0.01,
                shouldRetry: { error in
                    (error as? TestError) != .permanent
                }
            ) {
                attempts += 1
                throw TestError.permanent
            }
            Issue.record("Should have thrown")
        } catch {
            #expect(attempts == 1)
        }
    }

    // MARK: - Dexcom Retry Logic

    @Test("isDexcomRetryable: rate limited is retryable")
    func rateLimitedRetryable() {
        #expect(isDexcomRetryable(DexcomError.rateLimited))
    }

    @Test("isDexcomRetryable: auth errors are NOT retryable")
    func authNotRetryable() {
        #expect(!isDexcomRetryable(DexcomError.notAuthenticated))
        #expect(!isDexcomRetryable(DexcomError.authFailed("test")))
    }

    @Test("isDexcomRetryable: server errors (5xx) are retryable")
    func serverErrorRetryable() {
        #expect(isDexcomRetryable(DexcomError.httpError(500)))
        #expect(isDexcomRetryable(DexcomError.httpError(503)))
    }

    @Test("isDexcomRetryable: client errors (4xx) are NOT retryable")
    func clientErrorNotRetryable() {
        #expect(!isDexcomRetryable(DexcomError.httpError(400)))
        #expect(!isDexcomRetryable(DexcomError.httpError(404)))
    }
}
