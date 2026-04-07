//
//  FastingTimerViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("FastingTimerViewModel Tests")
@MainActor
struct FastingTimerViewModelTests {

    @Test("Initial state is not fasting")
    func initialState() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        #expect(vm.isFasting == false)
        #expect(vm.fastingStartDate == nil)
        #expect(vm.progress == 0)
        #expect(vm.elapsedTime == 0)
    }

    @Test("Default plan is 16:8")
    func defaultPlan() {
        // Clear stored plan
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.selectedPlan)
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        #expect(vm.selectedPlan == .sixteen8)
    }

    @Test("Select plan updates correctly")
    func selectPlan() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectPlan(.eighteen6)
        #expect(vm.selectedPlan == .eighteen6)
    }

    @Test("Progress calculation is correct")
    func progressCalculation() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectedPlan = .sixteen8
        vm.isFasting = true
        // Simulate 8 hours elapsed (half of 16 hours)
        vm.fastingStartDate = Date().addingTimeInterval(-8 * 3600)

        let progress = vm.progress
        #expect(progress > 0.49 && progress < 0.51)
    }

    @Test("Completion detection works")
    func completionDetection() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectedPlan = .sixteen8
        vm.isFasting = true
        // Simulate 17 hours elapsed (more than 16)
        vm.fastingStartDate = Date().addingTimeInterval(-17 * 3600)

        #expect(vm.isCompleted == true)
        #expect(vm.progress == 1.0)
    }

    @Test("Remaining time is never negative")
    func remainingTimeNonNegative() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectedPlan = .sixteen8
        vm.isFasting = true
        // Simulate 20 hours elapsed (beyond target)
        vm.fastingStartDate = Date().addingTimeInterval(-20 * 3600)

        #expect(vm.remainingTime == 0)
    }

    @Test("Estimated end date is correct")
    func estimatedEndDate() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectedPlan = .sixteen8
        let startDate = Date()
        vm.fastingStartDate = startDate

        let expected = startDate.addingTimeInterval(16 * 3600)
        #expect(vm.estimatedEndDate != nil)

        if let endDate = vm.estimatedEndDate {
            let diff = abs(endDate.timeIntervalSince(expected))
            #expect(diff < 1.0)
        }
    }

    @Test("Time formatting works correctly")
    func timeFormatting() {
        let vm = FastingTimerViewModel(notificationService: NotificationService(), watchConnectivityService: MockWatchConnectivityService(), liveActivityService: MockLiveActivityService())
        vm.selectedPlan = .sixteen8
        vm.isFasting = true
        // 2 hours, 30 minutes, 45 seconds elapsed
        vm.fastingStartDate = Date().addingTimeInterval(-(2 * 3600 + 30 * 60 + 45))

        let elapsed = vm.elapsedFormatted
        #expect(elapsed == "02:30:45")
    }
}
