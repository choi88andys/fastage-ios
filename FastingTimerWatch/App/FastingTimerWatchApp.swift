//
//  FastingTimerWatchApp.swift
//  FastingTimerWatch
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

@main
struct FastingTimerWatchApp: App {
    @State private var sessionService = WatchSessionService()

    var body: some Scene {
        WindowGroup {
            WatchTimerView(sessionService: sessionService)
        }
    }
}
