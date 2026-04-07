//
//  OnboardingView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct OnboardingView: View {
    @State private var viewModel = OnboardingViewModel()
    @State private var notificationService = NotificationService()
    @AppStorage(AppInfo.UserDefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @ScaledMetric(relativeTo: .largeTitle) private var heroIconSize: CGFloat = 80

    var body: some View {
        TabView(selection: $viewModel.currentPage) {
            welcomePage.tag(0)
            PlanSelectionView(viewModel: viewModel).tag(1)
            NotificationPermissionView(
                notificationService: notificationService,
                onComplete: completeOnboarding
            ).tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .animation(.easeInOut, value: viewModel.currentPage)
    }

    private var welcomePage: some View {
        VStack(spacing: DesignSystem.Spacing.xxl) {
            Spacer()

            Image(systemName: DesignSystem.Icon.moon)
                .font(.system(size: heroIconSize))
                .foregroundStyle(DesignSystem.Colors.fastingActive)

            Text(Strings.onboardingWelcomeTitle)
                .font(DesignSystem.Typography.headline)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(Strings.onboardingWelcomeBody)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignSystem.Spacing.xxl)

            Spacer()

            TimerControlButton(title: Strings.next) {
                viewModel.nextPage()
            }
            .padding(.horizontal, DesignSystem.Spacing.xxxl)
            .padding(.bottom, DesignSystem.Spacing.huge)
        }
    }

    private func completeOnboarding() {
        viewModel.completeOnboarding()
        hasCompletedOnboarding = true
    }
}
