//
//  FastingTimerWidgetBundle.swift
//  FastingTimerWidget
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import WidgetKit
import SwiftUI

@main
struct FastingTimerWidgetBundle: WidgetBundle {
    var body: some Widget {
        HomeWidget()
        LockScreenWidget()
        FastingLiveActivity()
    }
}
