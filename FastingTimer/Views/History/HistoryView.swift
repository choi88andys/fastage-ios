//
//  HistoryView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \FastingRecord.startDate, order: .reverse) private var records: [FastingRecord]
    @State private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: DesignSystem.Spacing.lg) {
                    CalendarView(
                        viewModel: viewModel,
                        records: records
                    )

                    // Show what's being filtered
                    if viewModel.selectedDate != nil {
                        HStack {
                            Text(viewModel.selectedDate?.formatted(.dateTime.month().day().weekday(.wide)) ?? "")
                                .font(DesignSystem.Typography.caption)
                                .foregroundStyle(DesignSystem.Colors.interactive)

                            Spacer()

                            Button {
                                withAnimation { viewModel.selectedDate = nil }
                            } label: {
                                Text(Strings.showAll)
                                    .font(DesignSystem.Typography.caption)
                                    .foregroundStyle(DesignSystem.Colors.textSecondary)
                            }
                        }
                    }

                    recordsList
                }
                .padding(.horizontal, DesignSystem.Layout.screenPadding)
            }
            .navigationTitle(Strings.history)
            .navigationBarTitleDisplayMode(.large)
            #if DEV_MODE
            .onAppear {
                if ProcessInfo.processInfo.arguments.contains("-screenshotScenario") {
                    viewModel.previousMonth()
                }
            }
            #endif
        }
    }

    /// Maximum records to display per page for scroll performance.
    private static let pageSize = 50

    @State private var displayLimit = HistoryView.pageSize

    private var recordsList: some View {
        LazyVStack(spacing: DesignSystem.Spacing.sm) {
            let filtered = viewModel.filteredRecords(from: records)

            if filtered.isEmpty {
                Text(Strings.noRecords)
                    .font(DesignSystem.Typography.body)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
                    .padding(.vertical, DesignSystem.Spacing.xxl)
            } else {
                let displayed = Array(filtered.prefix(displayLimit))
                ForEach(displayed, id: \.id) { record in
                    FastingRecordRow(record: record)
                }

                // Load more when user scrolls to bottom
                if displayed.count < filtered.count {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .onAppear {
                            displayLimit += Self.pageSize
                        }
                }
            }
        }
        .onChange(of: viewModel.selectedDate) { _, _ in
            displayLimit = Self.pageSize
        }
        .onChange(of: viewModel.selectedMonth) { _, _ in
            displayLimit = Self.pageSize
        }
    }
}
