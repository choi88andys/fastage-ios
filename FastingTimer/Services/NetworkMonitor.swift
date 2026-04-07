//
//  NetworkMonitor.swift
//  FastingTimer
//
//  Monitors network connectivity via NWPathMonitor.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import Network
import os

@MainActor
@Observable
final class NetworkMonitor {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "NetworkMonitor")
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.andygile.fastingtimer.networkmonitor")

    var isConnected = true
    var connectionType: ConnectionType = .unknown

    enum ConnectionType: String {
        case wifi
        case cellular
        case wiredEthernet
        case unknown
    }

    init() {
        startMonitoring()
    }

    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let wasConnected = self.isConnected
                self.isConnected = path.status == .satisfied

                if path.usesInterfaceType(.wifi) {
                    self.connectionType = .wifi
                } else if path.usesInterfaceType(.cellular) {
                    self.connectionType = .cellular
                } else if path.usesInterfaceType(.wiredEthernet) {
                    self.connectionType = .wiredEthernet
                } else {
                    self.connectionType = .unknown
                }

                if wasConnected != self.isConnected {
                    self.logger.info("Network \(self.isConnected ? "connected" : "disconnected") via \(self.connectionType.rawValue)")
                }
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
