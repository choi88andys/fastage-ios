//
//  ExerciseLogView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Form for logging an exercise session.
struct ExerciseLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @ScaledMetric(relativeTo: .body) private var exerciseIconSize: CGFloat = 24

    @State private var selectedType: ExerciseType = .walking
    @State private var selectedIntensity: ExerciseIntensity = .moderate
    @State private var durationText: String = "30"
    @State private var date = Date()
    @State private var note: String = ""
    @State private var showSaveError = false

    var body: some View {
        NavigationStack {
            Form {
                Section(Strings.exerciseType) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: DesignSystem.Spacing.sm) {
                        ForEach(ExerciseType.allCases) { type in
                            Button {
                                selectedType = type
                            } label: {
                                VStack(spacing: DesignSystem.Spacing.xs) {
                                    Image(systemName: type.icon)
                                        .font(.system(size: exerciseIconSize))
                                    Text(type.displayName)
                                        .font(DesignSystem.Typography.small)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, DesignSystem.Spacing.sm)
                                .contentShape(Rectangle())
                                .background(
                                    selectedType == type
                                        ? DesignSystem.Colors.fastingActive.opacity(0.15)
                                        : Color.clear
                                )
                                .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.badge))
                                .overlay(
                                    RoundedRectangle(cornerRadius: DesignSystem.Radius.badge)
                                        .stroke(
                                            selectedType == type
                                                ? DesignSystem.Colors.fastingActive
                                                : DesignSystem.Colors.separator,
                                            lineWidth: 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(
                                selectedType == type
                                    ? DesignSystem.Colors.fastingActive
                                    : DesignSystem.Colors.textSecondary
                            )
                            .accessibilityLabel(type.displayName)
                            .accessibilityAddTraits(selectedType == type ? .isSelected : [])
                        }
                    }
                }

                Section(Strings.exerciseIntensity) {
                    Picker("", selection: $selectedIntensity) {
                        ForEach(ExerciseIntensity.allCases) { intensity in
                            Text(intensity.displayName).tag(intensity)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel(Strings.exerciseIntensity)
                }

                Section(Strings.exerciseDuration) {
                    HStack {
                        TextField("30", text: $durationText)
                            .keyboardType(.numberPad)
                            .accessibilityLabel(Strings.exerciseDuration)

                        Text(Strings.minutes)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                }

                Section {
                    DatePicker(Strings.glucoseEntryTime, selection: $date, in: ...Date())
                }
            }
            .navigationTitle(Strings.addExercise)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.save) { saveLog() }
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
        guard let duration = Double(durationText) else { return false }
        return duration > 0
    }

    private func saveLog() {
        guard let duration = Double(durationText) else { return }
        let log = ExerciseLog(
            date: date, exerciseType: selectedType,
            intensity: selectedIntensity, durationMinutes: duration, note: note
        )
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
