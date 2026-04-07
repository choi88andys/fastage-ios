//
//  DevToolsView.swift
//  FastingTimer
//
//  Debug panel for testing all features without waiting hours or having a CGM.
//  Only compiled in DEBUG builds.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

#if DEV_MODE
import SwiftUI
import SwiftData

struct DevToolsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FastingRecord.startDate, order: .reverse) private var records: [FastingRecord]
    @Query(sort: \GlucoseEntry.date, order: .reverse) private var glucoseEntries: [GlucoseEntry]
    let storeKitService: StoreKitService
    let healthKitService: HealthKitService
    @Bindable var timerViewModel: FastingTimerViewModel

    private let dev = DevConfiguration.shared
    @State private var showClearConfirm = false

    var body: some View {
        List {
            premiumSection
            timerSection
            mockDataSection
            glucoseSection
            dataInfoSection
            dangerSection
        }
        .navigationTitle("Dev Tools")
        .navigationBarTitleDisplayMode(.large)
        .alert("Clear All Data?", isPresented: $showClearConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) {
                dev.clearAllData(in: modelContext)
            }
        } message: {
            Text("This will delete all fasting records, glucose entries, meals, and exercises.")
        }
    }

    // MARK: - Premium

    private var premiumSection: some View {
        Section("Premium Override") {
            Toggle("Force Premium", isOn: Binding(
                get: { dev.premiumOverride == true },
                set: { dev.premiumOverride = $0 ? true : nil }
            ))

            HStack {
                Text("Actual Status")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(storeKitService.isPremium ? "Premium" : "Free")
                    .foregroundStyle(storeKitService.isPremium ? .green : .orange)
            }

            HStack {
                Text("Effective Status")
                    .foregroundStyle(.secondary)
                Spacer()
                let effective = dev.premiumOverride ?? storeKitService.isPremium
                Text(effective ? "Premium" : "Free")
                    .bold()
                    .foregroundStyle(effective ? .green : .orange)
            }
        }
    }

    // MARK: - Timer

    private var timerSection: some View {
        Section("Timer Control") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Time Offset: \(String(format: "%.1f", dev.fastingTimeOffsetHours))h")
                    .font(.headline)
                Slider(value: Binding(
                    get: { dev.fastingTimeOffsetHours },
                    set: { dev.fastingTimeOffsetHours = $0 }
                ), in: 0...48, step: 0.5)
                Text("Adds virtual hours to the current fast's elapsed time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Current Stage")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(timerViewModel.currentStage.title)
                    .foregroundStyle(timerViewModel.currentStage.color)
            }

            // Quick presets
            HStack(spacing: 8) {
                ForEach([4.0, 8.0, 12.0, 16.0, 20.0, 24.0], id: \.self) { hours in
                    Button("\(Int(hours))h") {
                        dev.fastingTimeOffsetHours = hours
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            Button("Start Fast (if not active)") {
                if !timerViewModel.isFasting {
                    timerViewModel.startFasting(modelContext: modelContext)
                }
            }
            .disabled(timerViewModel.isFasting)
        }
    }

    // MARK: - Mock Data

    private var mockDataSection: some View {
        Section("Mock Fasting Data") {
            Button("Generate 30 Records (1 month)") {
                dev.generateMockFastingRecords(count: 30, in: modelContext)
            }

            Button("Generate 100 Records (3+ months)") {
                dev.generateMockFastingRecords(count: 100, in: modelContext)
            }

            Button("Generate 7 Records (1 week)") {
                dev.generateMockFastingRecords(count: 7, in: modelContext)
            }
        }
    }

    // MARK: - Glucose

    private var glucoseSection: some View {
        Section("Mock Glucose Data") {
            Button("Generate 7 Days Manual Entries") {
                dev.generateMockGlucoseEntries(days: 7, in: modelContext)
            }

            Button("Generate 30 Days Manual Entries") {
                dev.generateMockGlucoseEntries(days: 30, in: modelContext)
            }

            Button("Populate HealthKit Mock (7 days CGM)") {
                dev.populateMockHealthKitGlucose(into: healthKitService, days: 7)
            }

            Button("Populate HealthKit Mock (30 days CGM)") {
                dev.populateMockHealthKitGlucose(into: healthKitService, days: 30)
            }

            HStack {
                Text("HealthKit Glucose Entries")
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(healthKitService.glucoseEntries.count)")
                    .monospacedDigit()
            }

            if let latest = healthKitService.latestGlucose {
                HStack {
                    Text("Latest Glucose")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(String(format: "%.0f", latest.valueMgDL)) mg/dL")
                    Text("(\(latest.source))")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
            }
        }
    }

    // MARK: - Data Info

    private var dataInfoSection: some View {
        Section("Current Data") {
            HStack {
                Text("Fasting Records")
                Spacer()
                Text("\(records.count)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Completed Fasts")
                Spacer()
                Text("\(records.filter(\.isCompleted).count)")
                    .monospacedDigit()
                    .foregroundStyle(.green)
            }

            HStack {
                Text("Glucose Entries (Manual)")
                Spacer()
                Text("\(glucoseEntries.count)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Is Fasting")
                Spacer()
                Text(timerViewModel.isFasting ? "Yes" : "No")
                    .foregroundStyle(timerViewModel.isFasting ? .green : .secondary)
            }
        }
    }

    // MARK: - Danger Zone

    private var dangerSection: some View {
        Section("Danger Zone") {
            Button("Clear All Data", role: .destructive) {
                showClearConfirm = true
            }

            Button("Reset Time Offset") {
                dev.fastingTimeOffset = 0
            }

            Button("Reset All Dev Settings") {
                dev.premiumOverride = nil
                dev.fastingTimeOffset = 0
            }
        }
    }
}
#endif
