//
//  PlanSelectionView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct PlanSelectionView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.xxl) {
            Spacer()

            Text(Strings.onboardingPlanTitle)
                .font(DesignSystem.Typography.headline)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(Strings.onboardingPlanBody)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignSystem.Spacing.xxl)

            VStack(spacing: DesignSystem.Spacing.md) {
                ForEach(FastingPlan.allCases) { plan in
                    planRow(for: plan)
                }
            }
            .padding(.horizontal, DesignSystem.Layout.screenPadding)

            Spacer()

            TimerControlButton(title: Strings.next) {
                viewModel.nextPage()
            }
            .padding(.horizontal, DesignSystem.Spacing.xxxl)
            .padding(.bottom, DesignSystem.Spacing.huge)
        }
    }

    private func planRow(for plan: FastingPlan) -> some View {
        Button {
            if !plan.requiresPremium {
                viewModel.selectedPlan = plan
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                    HStack(spacing: DesignSystem.Spacing.sm) {
                        Text(plan.displayName)
                            .font(DesignSystem.Typography.subtitle)

                        if plan.requiresPremium {
                            PremiumBadgeView()
                        }
                    }

                    Text(plan.localizedDescription)
                        .font(DesignSystem.Typography.caption)
                        .foregroundStyle(DesignSystem.Colors.textSecondary)
                }

                Spacer()

                if viewModel.selectedPlan == plan {
                    Image(systemName: DesignSystem.Icon.checkmark)
                        .foregroundStyle(DesignSystem.Colors.fastingActive)
                }
            }
            .padding(DesignSystem.Spacing.lg)
            .background(
                viewModel.selectedPlan == plan
                    ? DesignSystem.Colors.fastingActive.opacity(0.1)
                    : DesignSystem.Colors.secondaryBackground
            )
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.Radius.card)
                    .stroke(
                        viewModel.selectedPlan == plan
                            ? DesignSystem.Colors.fastingActive
                            : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .foregroundStyle(DesignSystem.Colors.textPrimary)
        .opacity(plan.requiresPremium ? 0.6 : 1.0)
    }
}
