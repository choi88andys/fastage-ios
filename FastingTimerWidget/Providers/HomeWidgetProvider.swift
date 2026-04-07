//
//  HomeWidgetProvider.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WidgetKit
import SwiftUI

struct HomeWidgetEntry: TimelineEntry {
    let date: Date
    let state: FastingState
}

struct HomeWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> HomeWidgetEntry {
        HomeWidgetEntry(date: .now, state: .empty)
    }

    func getSnapshot(in context: Context, completion: @escaping (HomeWidgetEntry) -> Void) {
        let entry = HomeWidgetEntry(date: .now, state: FastingState.load())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HomeWidgetEntry>) -> Void) {
        let state = FastingState.load()
        let entry = HomeWidgetEntry(date: .now, state: state)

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
