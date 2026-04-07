//
//  NotificationPermissionView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct NotificationPermissionView: View {
    let notificationService: NotificationService
    let onComplete: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var heroIconSize: CGFloat = 80

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.xxl) {
            Spacer()

            Image(systemName: DesignSystem.Icon.bell)
                .font(.system(size: heroIconSize))
                .foregroundStyle(DesignSystem.Colors.fastingActive)

            Text(Strings.onboardingNotificationTitle)
                .font(DesignSystem.Typography.headline)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(Strings.onboardingNotificationBody)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignSystem.Spacing.xxl)

            Spacer()

            VStack(spacing: DesignSystem.Spacing.md) {
                TimerControlButton(title: Strings.enableNotifications) {
                    Task {
                        _ = await notificationService.requestAuthorization()
                        onComplete()
                    }
                }

                Button(Strings.maybeLater) {
                    onComplete()
                }
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
            }
            .padding(.horizontal, DesignSystem.Spacing.xxxl)
            .padding(.bottom, DesignSystem.Spacing.huge)
        }
    }
}
