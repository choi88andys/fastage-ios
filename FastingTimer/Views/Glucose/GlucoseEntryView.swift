//
//  GlucoseEntryView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Form for manually logging a glucose reading.
struct GlucoseEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var glucoseValue: String = ""
    @State private var selectedContext: GlucoseContext = .fasting
    @State private var date = Date()
    @State private var note: String = ""
    @State private var showSaveError = false

    var body: some View {
        NavigationStack {
            Form {
                Section(Strings.currentGlucose) {
                    HStack {
                        TextField("0", text: $glucoseValue)
                            .keyboardType(.decimalPad)
                            .font(DesignSystem.Typography.headline)

                        Text(Strings.glucoseUnit)
                            .font(DesignSystem.Typography.caption)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                }

                Section(Strings.glucoseContextTitle) {
                    ForEach(GlucoseContext.allCases) { context in
                        Button {
                            selectedContext = context
                        } label: {
                            HStack {
                                Image(systemName: context.icon)
                                    .foregroundStyle(DesignSystem.Colors.glucose)
                                    .frame(width: 24)

                                Text(context.displayName)
                                    .foregroundStyle(DesignSystem.Colors.textPrimary)

                                Spacer()

                                if selectedContext == context {
                                    Image(systemName: DesignSystem.Icon.checkmark)
                                        .foregroundStyle(DesignSystem.Colors.fastingActive)
                                }
                            }
                        }
                        .accessibilityLabel(context.displayName)
                        .accessibilityAddTraits(selectedContext == context ? .isSelected : [])
                    }
                }

                Section {
                    DatePicker(Strings.glucoseEntryTime, selection: $date, in: ...Date())
                }

                Section(Strings.glucoseEntryNote) {
                    TextField(Strings.glucoseEntryNotePlaceholder, text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(Strings.addGlucose)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.save) { saveEntry() }
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                }
            }
            .alert(Strings.saveErrorTitle, isPresented: $showSaveError) {
                Button(Strings.ok) {}
            } message: {
                Text(Strings.saveErrorMessage)
            }
        }
    }

    private var isValid: Bool {
        guard let value = Double(glucoseValue) else { return false }
        return value > 0 && value < 600
    }

    private func saveEntry() {
        guard let value = Double(glucoseValue) else { return }
        let entry = GlucoseEntry(value: value, date: date, context: selectedContext, note: note)
        modelContext.insert(entry)
        do {
            try modelContext.save()
            HapticService.notification(.success)
            dismiss()
        } catch {
            showSaveError = true
            HapticService.notification(.error)
        }
    }
}
