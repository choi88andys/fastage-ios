//
//  PlanSelectorView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Horizontally scrolling plan picker that extends edge-to-edge via fullBleedInset.
/// Must be placed inside a screenPadding-constrained parent for correct alignment.
struct PlanSelectorView: View {
    let selectedPlan: FastingPlan
    let isPremium: Bool
    let isDisabled: Bool
    let onSelect: (FastingPlan) -> Void
    let onPaywall: () -> Void

    @ScaledMetric(relativeTo: .caption2) private var planDetailSize: CGFloat = 9
    @ScaledMetric(relativeTo: .caption2) private var lockIconSize: CGFloat = 8

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignSystem.Spacing.sm) {
                ForEach(FastingPlan.allCases) { plan in
                    planButton(for: plan)
                }
            }
            .padding(.horizontal, DesignSystem.Layout.screenPadding)
        }
        .padding(.horizontal, DesignSystem.Layout.fullBleedInset)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1.0)
    }

    private func planButton(for plan: FastingPlan) -> some View {
        Button {
            if plan.requiresPremium && !isPremium {
                onPaywall()
            } else {
                onSelect(plan)
            }
        } label: {
            VStack(spacing: DesignSystem.Spacing.xxs) {
                Text(plan.displayName)
                    .font(DesignSystem.Typography.caption)
                    .fontWeight(selectedPlan == plan ? .bold : .regular)

                Text(plan.difficultyLevel)
                    .font(.system(size: planDetailSize))
                    .foregroundStyle(DesignSystem.Colors.textTertiary)

                if plan.requiresPremium && !isPremium {
                    Image(systemName: DesignSystem.Icon.lock)
                        .font(.system(size: lockIconSize))
                        .foregroundStyle(DesignSystem.Colors.premium)
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.md)
            .padding(.vertical, DesignSystem.Spacing.sm)
            .background(
                selectedPlan == plan
                    ? DesignSystem.Colors.fastingActive.opacity(0.15)
                    : Color.clear
            )
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(
                        selectedPlan == plan
                            ? DesignSystem.Colors.fastingActive
                            : DesignSystem.Colors.separator,
                        lineWidth: 1
                    )
            )
        }
        .foregroundStyle(
            selectedPlan == plan
                ? DesignSystem.Colors.fastingActive
                : DesignSystem.Colors.textSecondary
        )
        .accessibilityLabel("\(plan.displayName), \(plan.difficultyLevel)")
        .accessibilityHint(plan.requiresPremium && !isPremium ? Strings.accessibilityPremiumRequired : "")
        .accessibilityAddTraits(selectedPlan == plan ? .isSelected : [])
        .accessibilityIdentifier("planSelector_\(plan.rawValue)")
    }
}

// MARK: - Preview

#Preview("Plan Selector — iPhone SE") {
    previewHost(.sixteen8)
}

#Preview("Plan Selector — iPhone 16") {
    previewHost(.sixteen8)
}

#Preview("Plan Selector — iPhone 16 Pro Max") {
    previewHost(.sixteen8)
}

#Preview("Plan Selector — Free user, first plan") {
    previewHost(.twelve12, isPremium: false)
}

#Preview("Plan Selector — Premium user, OMAD") {
    previewHost(.omad, isPremium: true)
}

#Preview("Plan Selector — Dynamic Type Accessibility XXL") {
    previewHost(.sixteen8)
        .environment(\.dynamicTypeSize, .accessibility1)
}

private func previewHost(
    _ plan: FastingPlan,
    isPremium: Bool = false
) -> some View {
    PlanSelectorView(
        selectedPlan: plan,
        isPremium: isPremium,
        isDisabled: false,
        onSelect: { _ in },
        onPaywall: {}
    )
    .padding(.horizontal, DesignSystem.Layout.screenPadding)
}
