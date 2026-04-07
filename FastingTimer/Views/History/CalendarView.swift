//
//  CalendarView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct CalendarView: View {
    @Bindable var viewModel: HistoryViewModel
    let records: [FastingRecord]

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: DesignSystem.Spacing.xs),
        count: 7
    )
    private static let weekdaySymbols: [String] = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        return formatter.veryShortWeekdaySymbols
    }()

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            monthNavigator
            weekdayHeaders
            daysGrid
        }
        .padding(DesignSystem.Spacing.lg)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
        .gesture(monthSwipeGesture)
        .animation(.easeInOut(duration: Values.animationDuration), value: viewModel.selectedMonth)
    }

    // MARK: - Month Navigator

    private var monthNavigator: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            Button { withAnimation { viewModel.previousMonth() } } label: {
                Image(systemName: "chevron.left")
                    .font(DesignSystem.Typography.subtitle)
                    .frame(minWidth: DesignSystem.Layout.minTouchTarget,
                           minHeight: DesignSystem.Layout.minTouchTarget)
            }
            .accessibilityLabel(Strings.accessibilityPreviousMonth)

            Spacer()

            // Tappable month title — tap to return to today
            Button {
                withAnimation { viewModel.goToToday() }
            } label: {
                VStack(spacing: 0) {
                    Text(viewModel.displayedMonthString)
                        .font(DesignSystem.Typography.subtitle)
                        .foregroundStyle(DesignSystem.Colors.textPrimary)

                    if !viewModel.isCurrentMonth {
                        Text(Strings.tapToReturnToday)
                            .font(DesignSystem.Typography.small)
                            .foregroundStyle(DesignSystem.Colors.interactive)
                    }
                }
            }

            Spacer()

            Button { withAnimation { viewModel.nextMonth() } } label: {
                Image(systemName: "chevron.right")
                    .font(DesignSystem.Typography.subtitle)
                    .frame(minWidth: DesignSystem.Layout.minTouchTarget,
                           minHeight: DesignSystem.Layout.minTouchTarget)
            }
            .disabled(viewModel.isCurrentMonth)
            .opacity(viewModel.isCurrentMonth ? 0.3 : 1.0)
            .accessibilityLabel(Strings.accessibilityNextMonth)
        }
        .foregroundStyle(DesignSystem.Colors.textPrimary)
    }

    // MARK: - Weekday Headers

    private var weekdayHeaders: some View {
        LazyVGrid(columns: columns, spacing: DesignSystem.Spacing.xs) {
            ForEach(Array(Self.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }
        }
    }

    // MARK: - Days Grid

    private var daysGrid: some View {
        LazyVGrid(columns: columns, spacing: DesignSystem.Spacing.xs) {
            let offset = viewModel.firstWeekdayOfMonth() - 1
            ForEach(0..<offset, id: \.self) { _ in
                Text("")
                    .frame(width: DesignSystem.Component.CalendarDay.size,
                           height: DesignSystem.Component.CalendarDay.size)
            }

            ForEach(viewModel.daysInMonth(), id: \.self) { date in
                dayCell(for: date)
                    .onTapGesture { viewModel.selectDate(date) }
                    .accessibilityLabel(dayCellAccessibilityLabel(for: date))
                    .accessibilityAddTraits(date <= Date() ? .isButton : [])
            }
        }
    }

    private func dayCell(for date: Date) -> some View {
        let isToday = date.isSameDay(as: Date())
        let isSelected = viewModel.selectedDate?.isSameDay(as: date) == true
        let completed = viewModel.isCompleted(on: date, from: records)
        let hasRecord = viewModel.hasRecord(on: date, from: records)
        let isFuture = date > Date()

        return Text("\(date.dayOfMonth)")
            .font(DesignSystem.Typography.caption)
            .fontWeight(isToday ? .bold : .regular)
            .foregroundStyle(
                isFuture ? DesignSystem.Colors.textTertiary :
                completed || isSelected ? .white :
                DesignSystem.Colors.textPrimary
            )
            .frame(
                width: DesignSystem.Component.CalendarDay.size,
                height: DesignSystem.Component.CalendarDay.size
            )
            .background(
                Circle()
                    .fill(
                        isSelected
                            ? DesignSystem.Colors.interactive
                            : completed
                                ? DesignSystem.Component.CalendarDay.completedColor
                                : hasRecord
                                    ? DesignSystem.Component.CalendarDay.incompleteColor.opacity(0.3)
                                    : DesignSystem.Component.CalendarDay.emptyColor
                    )
            )
            .overlay(
                Circle()
                    .stroke(
                        isToday ? DesignSystem.Component.CalendarDay.todayBorderColor : .clear,
                        lineWidth: 2
                    )
            )
            .overlay(alignment: .bottomTrailing) {
                if completed && !isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.white, DesignSystem.Component.CalendarDay.completedColor)
                        .offset(x: 2, y: 2)
                }
            }
            .animation(.easeInOut(duration: 0.15), value: isSelected)
    }

    // MARK: - Accessibility

    private func dayCellAccessibilityLabel(for date: Date) -> String {
        let dayString = date.formatted(.dateTime.month(.wide).day())
        let completed = viewModel.isCompleted(on: date, from: records)
        let hasRecord = viewModel.hasRecord(on: date, from: records)

        if completed {
            return "\(dayString), \(Strings.accessibilityFastingCompleted)"
        } else if hasRecord {
            return "\(dayString), \(Strings.accessibilityFastingIncomplete)"
        } else {
            return dayString
        }
    }

    // MARK: - Swipe Gesture

    private var monthSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 50, coordinateSpace: .local)
            .onEnded { value in
                let horizontal = value.translation.width
                if horizontal < -50 && !viewModel.isCurrentMonth {
                    withAnimation { viewModel.nextMonth() }
                } else if horizontal > 50 {
                    withAnimation { viewModel.previousMonth() }
                }
            }
    }
}
