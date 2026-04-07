//
//  InsightsCarouselView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct InsightsCarouselView: View {
    let records: [FastingRecord]
    @State private var viewModel = InsightsViewModel()
    @State private var insights: [Insight] = []

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            Text(Strings.personalInsights)
                .font(DesignSystem.Typography.subtitle)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .padding(.horizontal, DesignSystem.Layout.screenPadding)

            if insights.isEmpty {
                emptyState
                    .padding(.horizontal, DesignSystem.Layout.screenPadding)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DesignSystem.Spacing.md) {
                        ForEach(insights) { insight in
                            InsightCardView(insight: insight)
                        }
                    }
                    .padding(.horizontal, DesignSystem.Layout.screenPadding)
                }
            }
        }
        .padding(.horizontal, DesignSystem.Layout.fullBleedInset)
        .onChange(of: records.count) {
            insights = viewModel.generateInsights(from: records)
        }
        .onAppear {
            insights = viewModel.generateInsights(from: records)
        }
    }

    private var emptyState: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: DesignSystem.Icon.insights)
                .font(.system(size: 24))
                .foregroundStyle(DesignSystem.Colors.textTertiary)

            VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                Text(Strings.insightsEmptyTitle)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
                Text(Strings.insightsEmptyBody)
                    .font(DesignSystem.Typography.small)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }
}
