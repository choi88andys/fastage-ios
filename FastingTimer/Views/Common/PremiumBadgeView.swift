//
//  PremiumBadgeView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct PremiumBadgeView: View {
    @ScaledMetric(relativeTo: .caption2) private var iconSize: CGFloat = 9

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.xxs) {
            Image(systemName: DesignSystem.Icon.crown)
                .font(.system(size: iconSize))
            Text(Strings.premium)
                .font(DesignSystem.Component.PremiumBadge.font)
        }
        .padding(.horizontal, DesignSystem.Spacing.sm)
        .padding(.vertical, DesignSystem.Spacing.xxs)
        .background(DesignSystem.Component.PremiumBadge.background)
        .foregroundStyle(DesignSystem.Component.PremiumBadge.foreground)
        .clipShape(Capsule())
    }
}
