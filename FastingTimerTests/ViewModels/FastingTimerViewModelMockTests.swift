//
//  FastingTimerViewModelMockTests.swift
//  FastingTimerTests
//
//  Tests using mock services to verify ViewModel interaction patterns.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("FastingTimerViewModel Mock Integration Tests")
@MainActor
struct FastingTimerViewModelMockTests {

    private func makeVM() -> (FastingTimerViewModel, MockNotificationService, MockWatchConnectivityService) {
        let notif = MockNotificationService()
        let watch = MockWatchConnectivityService()
        // Clear persisted state so each test starts fresh
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.selectedPlan)
        FastingState.empty.save()
        let vm = FastingTimerViewModel(notificationService: notif, watchConnectivityService: watch, liveActivityService: MockLiveActivityService())
        return (vm, notif, watch)
    }

    @Test("Select plan syncs to watch")
    func selectPlanSyncsToWatch() {
        let (vm, _, watch) = makeVM()
        vm.selectPlan(.eighteen6)
        #expect(watch.sendTimerStateCalled)
        #expect(watch.lastSentPlanRawValue == "18:6")
    }

    @Test("Select plan persists to UserDefaults")
    func selectPlanPersists() {
        let (vm, _, _) = makeVM()
        vm.selectPlan(.twenty4)
        let stored = UserDefaults.standard.string(forKey: AppInfo.UserDefaultsKey.selectedPlan)
        #expect(stored == "20:4")
    }

    @Test("Current stage reflects elapsed time")
    func currentStageReflectsElapsed() {
        let (vm, _, _) = makeVM()
        vm.selectedPlan = .sixteen8
        vm.isFasting = true
        // 14 hours in = should be in deep ketosis or autophagy range
        vm.fastingStartDate = Date().addingTimeInterval(-14 * 3600)
        let stage = vm.currentStage
        #expect(stage != .fed)
    }

    @Test("onForeground syncs to watch")
    func onForegroundSyncs() {
        let (vm, _, watch) = makeVM()
        watch.sendTimerStateCalled = false
        vm.onForeground()
        #expect(watch.sendTimerStateCalled)
    }
}
