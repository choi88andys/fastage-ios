//
//  NetworkRetry.swift
//  FastingTimer
//
//  Generic retry with exponential backoff for network operations.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import os

/// Retries an async throwing operation with exponential backoff.
///
/// - Parameters:
///   - maxAttempts: Maximum number of attempts (default 3).
///   - initialDelay: Base delay in seconds before first retry (default 1).
///   - maxDelay: Maximum delay cap in seconds (default 30).
///   - shouldRetry: Closure to determine if a specific error is retryable.
///   - operation: The async throwing operation to retry.
/// - Returns: The result of the operation.
func withRetry<T>(
    maxAttempts: Int = 3,
    initialDelay: TimeInterval = 1.0,
    maxDelay: TimeInterval = 30.0,
    shouldRetry: @Sendable (Error) -> Bool = { _ in true },
    operation: @Sendable () async throws -> T
) async throws -> T {
    let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "NetworkRetry")
    var lastError: Error?

    for attempt in 1...maxAttempts {
        do {
            return try await operation()
        } catch {
            lastError = error

            if attempt == maxAttempts || !shouldRetry(error) {
                logger.error("Retry exhausted after \(attempt) attempts: \(error.localizedDescription)")
                throw error
            }

            // Exponential backoff with jitter
            let baseDelay = initialDelay * pow(2.0, Double(attempt - 1))
            let jitter = Double.random(in: 0...0.5)
            let delay = min(baseDelay + jitter, maxDelay)

            logger.info("Retry \(attempt)/\(maxAttempts) after \(String(format: "%.1f", delay))s: \(error.localizedDescription)")
            try await Task.sleep(for: .seconds(delay))
        }
    }

    throw lastError!
}

/// Determines if a Dexcom API error is retryable.
@Sendable func isDexcomRetryable(_ error: Error) -> Bool {
    guard let dexcomError = error as? DexcomError else { return true }
    switch dexcomError {
    case .rateLimited, .invalidResponse:
        return true
    case .notAuthenticated, .authFailed, .invalidURL:
        // Auth errors should not be retried — they need user action
        return false
    case .httpError(let code):
        // Retry server errors (5xx), not client errors (4xx)
        return code >= 500
    }
}
