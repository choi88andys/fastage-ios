//
//  AchievementsGridView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct AchievementsGridView: View {
    let records: [FastingRecord]
    @State private var viewModel = AchievementsViewModel()
    @State private var unlocked: Set<Achievement> = []

    private let columns = [
        GridItem(.flexible(), spacing: DesignSystem.Spacing.sm),
        GridItem(.flexible(), spacing: DesignSystem.Spacing.sm),
        GridItem(.flexible(), spacing: DesignSystem.Spacing.sm),
        GridItem(.flexible(), spacing: DesignSystem.Spacing.sm)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            HStack {
                Text(Strings.achievements)
                    .font(DesignSystem.Typography.subtitle)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)

                Spacer()

                Text("\(unlocked.count)/\(Achievement.allCases.count)")
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }

            LazyVGrid(columns: columns, spacing: DesignSystem.Spacing.lg) {
                ForEach(Achievement.allCases) { achievement in
                    AchievementCardView(
                        achievement: achievement,
                        isUnlocked: unlocked.contains(achievement),
                        progress: viewModel.progress(for: achievement, from: records)
                    )
                }
            }
        }
        .padding(DesignSystem.Layout.cardPadding)
        .background(DesignSystem.Component.StatCard.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
        .onChange(of: records.count) {
            unlocked = viewModel.unlockedAchievements(from: records)
        }
        .onAppear {
            unlocked = viewModel.unlockedAchievements(from: records)
        }
    }
}
