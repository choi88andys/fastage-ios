//
//  OnboardingViewModelTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("OnboardingViewModel Tests")
@MainActor
struct OnboardingViewModelTests {

    // MARK: - Initial State

    @Test("Initial state starts at page 0")
    func initialState() {
        let vm = OnboardingViewModel()
        #expect(vm.currentPage == 0)
        #expect(vm.selectedPlan == .sixteen8)
        #expect(!vm.isLastPage)
        #expect(!vm.canGoBack)
    }

    // MARK: - Navigation

    @Test("Next page advances correctly")
    func nextPage() {
        let vm = OnboardingViewModel()
        vm.nextPage()
        #expect(vm.currentPage == 1)
        #expect(vm.canGoBack)
    }

    @Test("Previous page goes back")
    func previousPage() {
        let vm = OnboardingViewModel()
        vm.nextPage()
        vm.previousPage()
        #expect(vm.currentPage == 0)
        #expect(!vm.canGoBack)
    }

    @Test("Cannot go back from first page")
    func cannotGoBackFromFirst() {
        let vm = OnboardingViewModel()
        vm.previousPage()
        #expect(vm.currentPage == 0)
    }

    @Test("Cannot advance past last page")
    func cannotAdvancePastLast() {
        let vm = OnboardingViewModel()
        for _ in 0..<10 {
            vm.nextPage()
        }
        #expect(vm.currentPage == vm.totalPages - 1)
        #expect(vm.isLastPage)
    }

    @Test("isLastPage is true on final page")
    func isLastPage() {
        let vm = OnboardingViewModel()
        for _ in 0..<(vm.totalPages - 1) {
            vm.nextPage()
        }
        #expect(vm.isLastPage)
    }

    // MARK: - Completion

    @Test("Complete onboarding saves to UserDefaults")
    func completeOnboarding() {
        let vm = OnboardingViewModel()
        vm.selectedPlan = .eighteen6

        // Clean up before test
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.hasCompletedOnboarding)
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.selectedPlan)

        vm.completeOnboarding()

        #expect(UserDefaults.standard.bool(forKey: AppInfo.UserDefaultsKey.hasCompletedOnboarding) == true)
        #expect(UserDefaults.standard.string(forKey: AppInfo.UserDefaultsKey.selectedPlan) == "18:6")

        // Clean up after test
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.hasCompletedOnboarding)
        UserDefaults.standard.removeObject(forKey: AppInfo.UserDefaultsKey.selectedPlan)
    }
}
