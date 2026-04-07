//
//  MealLogView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Form for logging a meal with optional carb count.
struct MealLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var selectedType: MealType = .lunch
    @State private var carbsText: String = ""
    @State private var date = Date()
    @State private var note: String = ""
    @State private var showSaveError = false

    var body: some View {
        NavigationStack {
            Form {
                Section(Strings.mealType) {
                    ForEach(MealType.allCases) { type in
                        Button {
                            selectedType = type
                        } label: {
                            HStack {
                                Image(systemName: type.icon)
                                    .foregroundStyle(DesignSystem.Colors.eatingWindow)
                                    .frame(width: 24)

                                Text(type.displayName)
                                    .foregroundStyle(DesignSystem.Colors.textPrimary)

                                Spacer()

                                if selectedType == type {
                                    Image(systemName: DesignSystem.Icon.checkmark)
                                        .foregroundStyle(DesignSystem.Colors.fastingActive)
                                }
                            }
                        }
                        .accessibilityLabel(type.displayName)
                        .accessibilityAddTraits(selectedType == type ? .isSelected : [])
                    }
                }

                Section {
                    HStack {
                        TextField("0", text: $carbsText)
                            .keyboardType(.decimalPad)

                        Text("g")
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                } header: {
                    Text(Strings.mealCarbs)
                } footer: {
                    Text(Strings.mealCarbsHint)
                        .font(DesignSystem.Typography.small)
                }

                Section {
                    DatePicker(Strings.glucoseEntryTime, selection: $date, in: ...Date())
                }

                Section(Strings.glucoseEntryNote) {
                    TextField(Strings.mealNotePlaceholder, text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(Strings.addMeal)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.save) { saveLog() }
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

    private func saveLog() {
        let carbs = Double(carbsText)
        let log = MealLog(date: date, mealType: selectedType, carbsGrams: carbs, note: note)
        modelContext.insert(log)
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
