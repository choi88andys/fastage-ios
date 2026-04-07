//
//  OnboardingViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class OnboardingViewModel {
    var currentPage: Int = 0
    var selectedPlan: FastingPlan = .sixteen8

    let totalPages = Values.onboardingPageCount

    var isLastPage: Bool {
        currentPage == totalPages - 1
    }

    var canGoBack: Bool {
        currentPage > 0
    }

    func nextPage() {
        guard currentPage < totalPages - 1 else { return }
        currentPage += 1
    }

    func previousPage() {
        guard currentPage > 0 else { return }
        currentPage -= 1
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: AppInfo.UserDefaultsKey.hasCompletedOnboarding)
        UserDefaults.standard.set(selectedPlan.rawValue, forKey: AppInfo.UserDefaultsKey.selectedPlan)
    }
}
