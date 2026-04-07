//
//  InsightCardView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct InsightCardView: View {
    let insight: Insight

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            Image(systemName: insight.icon)
                .font(.system(size: 20))
                .foregroundStyle(insight.color)

            Text(insight.title)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)

            Text(insight.value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            Text(insight.detail)
                .font(DesignSystem.Typography.small)
                .foregroundStyle(DesignSystem.Colors.textTertiary)
                .lineLimit(2)
        }
        .frame(width: 150, alignment: .leading)
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
