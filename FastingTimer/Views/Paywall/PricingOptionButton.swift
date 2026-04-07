//
//  PricingOptionButton.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct PricingOptionButton: View {
    let title: String
    let price: String
    let isSelected: Bool
    var badge: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                    HStack(spacing: DesignSystem.Spacing.sm) {
                        Text(title)
                            .font(DesignSystem.Typography.subtitle)

                        if let badge {
                            Text(badge)
                                .font(DesignSystem.Typography.small)
                                .padding(.horizontal, DesignSystem.Spacing.sm)
                                .padding(.vertical, DesignSystem.Spacing.xxs)
                                .background(DesignSystem.Colors.premium.opacity(0.2))
                                .clipShape(Capsule())
                        }
                    }
                }

                Spacer()

                Text(price)
                    .font(DesignSystem.Typography.subtitle)
            }
            .padding(DesignSystem.Spacing.lg)
            .background(
                isSelected
                    ? DesignSystem.Component.PaywallButton.selectedBackground.opacity(0.1)
                    : DesignSystem.Component.PaywallButton.unselectedBackground
            )
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Component.PaywallButton.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.Component.PaywallButton.cornerRadius)
                    .stroke(
                        isSelected
                            ? DesignSystem.Colors.premium
                            : DesignSystem.Colors.separator,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .foregroundStyle(
            isSelected
                ? DesignSystem.Component.PaywallButton.selectedBackground
                : DesignSystem.Component.PaywallButton.unselectedForeground
        )
        .accessibilityLabel("\(title), \(price)\(badge.map { ", \($0)" } ?? "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
