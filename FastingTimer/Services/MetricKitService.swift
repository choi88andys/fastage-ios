//
//  MetricKitService.swift
//  FastingTimer
//
//  Privacy-respecting crash and performance diagnostics using Apple's MetricKit.
//  No third-party analytics — all data stays on-device or goes through Apple.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import MetricKit
import os

/// Collects crash diagnostics and performance metrics via MetricKit.
/// Apple delivers diagnostic payloads ~24h after events occur.
final class MetricKitService: NSObject, @unchecked Sendable {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "MetricKit")

    override init() {
        super.init()
        MXMetricManager.shared.add(self)
        logger.info("MetricKit subscriber registered")
    }

    deinit {
        MXMetricManager.shared.remove(self)
    }
}

// MARK: - MXMetricManagerSubscriber

extension MetricKitService: MXMetricManagerSubscriber {

    /// Called ~once per day with aggregated performance metrics.
    func didReceive(_ payloads: [MXMetricPayload]) {
        for payload in payloads {
            logger.info("MetricKit payload received: \(payload.timeStampBegin) – \(payload.timeStampEnd)")

            if let launchTime = payload.applicationLaunchMetrics {
                let histogram = launchTime.histogrammedTimeToFirstDraw
                logger.info("Time to first draw: \(histogram)")
            }
        }
    }

    /// Called when diagnostic reports (crashes, hangs, disk writes) are available.
    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for payload in payloads {
            // Crash diagnostics
            if let crashes = payload.crashDiagnostics {
                for crash in crashes {
                    logger.error("Crash diagnostic: \(crash.applicationVersion), signal: \(crash.signal ?? 0)")
                    logCallStack(crash.callStackTree)
                }
            }

            // Hang diagnostics (main thread blocked >250ms)
            if let hangs = payload.hangDiagnostics {
                for hang in hangs {
                    logger.warning("Hang diagnostic: duration=\(hang.hangDuration)")
                    logCallStack(hang.callStackTree)
                }
            }

            // CPU exception diagnostics
            if let cpuExceptions = payload.cpuExceptionDiagnostics {
                for exception in cpuExceptions {
                    logger.warning("CPU exception: \(exception.totalCPUTime)")
                }
            }

            // Disk write exception diagnostics
            if let diskWrites = payload.diskWriteExceptionDiagnostics {
                for write in diskWrites {
                    logger.warning("Disk write exception: \(write.totalWritesCaused)")
                }
            }
        }
    }

    // MARK: - Private

    private func logCallStack(_ tree: MXCallStackTree) {
        let data = tree.jsonRepresentation()
        if let json = String(data: data, encoding: .utf8) {
            // Log first 500 chars to avoid log truncation
            let truncated = String(json.prefix(500))
            logger.info("Call stack: \(truncated)")
        }
    }
}
