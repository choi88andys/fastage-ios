//
//  FastingRecordRow.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct FastingRecordRow: View {
    let record: FastingRecord
    @ScaledMetric(relativeTo: .body) private var statusIconSize: CGFloat = 20

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            // Status icon
            Image(systemName: record.isCompleted ? DesignSystem.Icon.checkmark : DesignSystem.Icon.xmark)
                .font(.system(size: statusIconSize))
                .foregroundStyle(
                    record.isCompleted
                        ? DesignSystem.Colors.fastingActive
                        : DesignSystem.Colors.warning
                )

            // Details
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                Text(record.plan?.displayName ?? record.planRawValue)
                    .font(DesignSystem.Typography.subtitle)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)

                HStack(spacing: DesignSystem.Spacing.sm) {
                    Text(formattedStart)
                    if record.endDate != nil {
                        Text("→")
                        Text(formattedEnd)
                    }
                }
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
            }

            Spacer()

            // Duration
            VStack(alignment: .trailing, spacing: DesignSystem.Spacing.xxs) {
                Text(record.actualDuration.formattedHM)
                    .font(DesignSystem.Typography.subtitle)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)

                Text(record.isCompleted ? Strings.completed : Strings.incomplete)
                    .font(DesignSystem.Typography.small)
                    .foregroundStyle(
                        record.isCompleted
                            ? DesignSystem.Colors.fastingActive
                            : DesignSystem.Colors.textSecondary
                    )
            }
        }
        .padding(DesignSystem.Spacing.md)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(record.plan?.displayName ?? record.planRawValue), \(record.actualDuration.formattedHM), \(record.isCompleted ? Strings.completed : Strings.incomplete)"
        )
    }

    // MARK: - Date Formatting

    /// Shows date prefix when start and end are on different days.
    private var spansDifferentDays: Bool {
        guard let endDate = record.endDate else { return false }
        return !record.startDate.isSameDay(as: endDate)
    }

    private var formattedStart: String {
        if spansDifferentDays {
            return record.startDate.formatted(.dateTime.month(.defaultDigits).day()) + " " + record.startDate.shortTimeString
        }
        return record.startDate.shortTimeString
    }

    private var formattedEnd: String {
        guard let endDate = record.endDate else { return "" }
        if spansDifferentDays {
            return endDate.formatted(.dateTime.month(.defaultDigits).day()) + " " + endDate.shortTimeString
        }
        return endDate.shortTimeString
    }
}
