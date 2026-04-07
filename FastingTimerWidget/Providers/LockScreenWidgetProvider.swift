//
//  LockScreenWidgetProvider.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WidgetKit
import SwiftUI

struct LockScreenWidgetEntry: TimelineEntry {
    let date: Date
    let state: FastingState
}

struct LockScreenWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> LockScreenWidgetEntry {
        // Clean empty state — no active fasting, no stale data
        LockScreenWidgetEntry(date: .now, state: .empty)
    }

    func getSnapshot(in context: Context, completion: @escaping (LockScreenWidgetEntry) -> Void) {
        if context.isPreview {
            // Widget gallery preview — show clean empty state
            let entry = LockScreenWidgetEntry(date: .now, state: .empty)
            completion(entry)
        } else {
            let entry = LockScreenWidgetEntry(date: .now, state: FastingState.load())
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LockScreenWidgetEntry>) -> Void) {
        let state = FastingState.load()
        let entry = LockScreenWidgetEntry(date: .now, state: state)

        let nextUpdate: Date
        if state.isActive {
            nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        } else {
            nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        }

        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}
