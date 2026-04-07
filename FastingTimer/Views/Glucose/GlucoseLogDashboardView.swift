//
//  GlucoseLogDashboardView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

/// Quick actions and recent activity timeline for manual glucose/meal/exercise logging.
/// Chart and stats are shown in HealthInsightsView (unified glucose display).
struct GlucoseLogDashboardView: View {
    @Query(sort: \GlucoseEntry.date, order: .reverse) private var glucoseEntries: [GlucoseEntry]
    @Query(sort: \MealLog.date, order: .reverse) private var mealLogs: [MealLog]
    @Query(sort: \ExerciseLog.date, order: .reverse) private var exerciseLogs: [ExerciseLog]

    @State private var showGlucoseEntry = false
    @State private var showMealLog = false
    @State private var showExerciseLog = false

    @ScaledMetric(relativeTo: .body) private var quickActionIconSize: CGFloat = 22

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.lg) {
            quickActions
            recentActivity
        }
        .sheet(isPresented: $showGlucoseEntry) { GlucoseEntryView() }
        .sheet(isPresented: $showMealLog) { MealLogView() }
        .sheet(isPresented: $showExerciseLog) { ExerciseLogView() }
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            quickActionButton(
                icon: DesignSystem.Icon.glucose,
                title: Strings.addGlucose,
                color: DesignSystem.Colors.glucose
            ) { showGlucoseEntry = true }

            quickActionButton(
                icon: "fork.knife",
                title: Strings.addMeal,
                color: DesignSystem.Colors.eatingWindow
            ) { showMealLog = true }

            quickActionButton(
                icon: "figure.run",
                title: Strings.addExercise,
                color: DesignSystem.Colors.fastingActive
            ) { showExerciseLog = true }
        }
    }

    private func quickActionButton(
        icon: String, title: String, color: Color, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: DesignSystem.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: quickActionIconSize))
                    .foregroundStyle(color)
                Text(title)
                    .font(DesignSystem.Typography.small)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.md)
            .background(DesignSystem.Colors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
        }
        .accessibilityLabel(title)
    }

    // MARK: - Recent Activity (grouped by date, limited to 7 days)

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            Text(Strings.recentActivity)
                .font(DesignSystem.Typography.subtitle)

            if glucoseEntries.isEmpty && mealLogs.isEmpty && exerciseLogs.isEmpty {
                Text(Strings.noGlucoseData)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else {
                let grouped = groupedTimeline()
                ForEach(grouped, id: \.date) { group in
                    VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                        Text(group.label)
                            .font(DesignSystem.Typography.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                            .padding(.top, DesignSystem.Spacing.xs)

                        ForEach(group.items) { item in
                            activityRow(item)
                        }
                    }
                }
            }
        }
    }

    private func activityRow(_ item: TimelineItem) -> some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: item.icon)
                .font(.system(size: 16))
                .foregroundStyle(item.color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)
                if !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .font(DesignSystem.Typography.small)
                        .foregroundStyle(DesignSystem.Colors.textTertiary)
                }
            }

            Spacer()

            Text(item.date.formatted(.dateTime.hour().minute()))
                .font(DesignSystem.Typography.small)
                .foregroundStyle(DesignSystem.Colors.textTertiary)
        }
        .padding(.vertical, DesignSystem.Spacing.xs)
    }

    // MARK: - Helpers

    private struct TimelineItem: Identifiable {
        let id: UUID
        let icon: String
        let title: String
        let subtitle: String
        let date: Date
        let color: Color
    }

    private struct DateGroup {
        let date: Date
        let label: String
        let items: [TimelineItem]
    }

    /// Groups timeline items by date, limited to last 7 days, max 5 items per day.
    private func groupedTimeline() -> [DateGroup] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let allItems = buildTimeline().filter { $0.date >= cutoff }
        let calendar = Calendar.current

        let grouped = Dictionary(grouping: allItems) { item in
            calendar.startOfDay(for: item.date)
        }

        return grouped.keys.sorted(by: >).prefix(7).map { dayStart in
            let items = (grouped[dayStart] ?? []).prefix(5)
            return DateGroup(
                date: dayStart,
                label: relativeDateLabel(for: dayStart),
                items: Array(items)
            )
        }
    }

    private func relativeDateLabel(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Today"
        } else if Calendar.current.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            return date.formatted(.dateTime.month().day().weekday(.wide))
        }
    }

    private func buildTimeline() -> [TimelineItem] {
        var items: [TimelineItem] = []

        for entry in glucoseEntries {
            items.append(TimelineItem(
                id: entry.id,
                icon: DesignSystem.Icon.glucose,
                title: "\(Int(entry.value)) \(Strings.glucoseUnit)",
                subtitle: entry.context.displayName,
                date: entry.date,
                color: DesignSystem.Colors.glucose
            ))
        }

        for meal in mealLogs {
            let carbsText = meal.carbsGrams.map { " · \(Int($0))g" } ?? ""
            items.append(TimelineItem(
                id: meal.id,
                icon: meal.mealType.icon,
                title: meal.mealType.displayName + carbsText,
                subtitle: meal.note,
                date: meal.date,
                color: DesignSystem.Colors.eatingWindow
            ))
        }

        for exercise in exerciseLogs {
            items.append(TimelineItem(
                id: exercise.id,
                icon: exercise.exerciseType.icon,
                title: "\(exercise.exerciseType.displayName) · \(Int(exercise.durationMinutes))min",
                subtitle: exercise.intensity.displayName,
                date: exercise.date,
                color: DesignSystem.Colors.fastingActive
            ))
        }

        return items.sorted { $0.date > $1.date }
    }
}
