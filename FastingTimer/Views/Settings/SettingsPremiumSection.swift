//
//  SettingsPremiumSection.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// Premium subscription and HealthKit connection sections for Settings.
struct SettingsPremiumSection: View {
    let storeKitService: StoreKitService
    let healthKitService: HealthKitService
    @Binding var showPaywall: Bool
    @State private var isRestoring = false
    @State private var isConnectingHealth = false

    var body: some View {
        Group {
            premiumSection
            healthKitSection
        }
    }

    // MARK: - Premium

    private var premiumSection: some View {
        Section {
            if storeKitService.isPremium {
                HStack {
                    Image(systemName: DesignSystem.Icon.crown)
                        .foregroundStyle(DesignSystem.Colors.premium)
                    Text(Strings.premium)
                    Spacer()
                    Image(systemName: DesignSystem.Icon.checkmark)
                        .foregroundStyle(DesignSystem.Colors.fastingActive)
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: DesignSystem.Icon.crown)
                            .foregroundStyle(DesignSystem.Colors.premium)
                        Text(Strings.upgradeToPremium)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)
                        Spacer()
                        Image(systemName: DesignSystem.Icon.chevronRight)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                }
            }

            Button {
                guard !isRestoring else { return }
                isRestoring = true
                Task {
                    await storeKitService.restorePurchases()
                    isRestoring = false
                }
            } label: {
                HStack {
                    if isRestoring {
                        ProgressView()
                            .frame(width: 20)
                    } else {
                        Image(systemName: DesignSystem.Icon.restore)
                            .foregroundStyle(DesignSystem.Colors.interactive)
                    }
                    Text(Strings.restorePurchases)
                        .foregroundStyle(DesignSystem.Colors.textPrimary)
                }
            }
            .disabled(isRestoring)
            .accessibilityLabel(Strings.restorePurchases)
            .accessibilityIdentifier("restorePurchasesButton")
        }
    }

    // MARK: - HealthKit

    private var healthKitSection: some View {
        Section {
            if healthKitService.isAvailable {
                Button {
                    guard !isConnectingHealth else { return }
                    isConnectingHealth = true
                    Task {
                        await healthKitService.connectAndFetch()
                        isConnectingHealth = false
                    }
                } label: {
                    HStack {
                        Image(systemName: DesignSystem.Icon.heart)
                            .foregroundStyle(DesignSystem.Colors.health)
                        Text(Strings.connectHealthKit)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)

                        Spacer()

                        if isConnectingHealth {
                            ProgressView()
                        } else if healthKitService.isAuthorized {
                            Image(systemName: DesignSystem.Icon.checkmark)
                                .foregroundStyle(DesignSystem.Colors.fastingActive)
                        } else {
                            Image(systemName: DesignSystem.Icon.chevronRight)
                                .foregroundStyle(DesignSystem.Colors.textSecondary)
                        }
                    }
                }
                .disabled(isConnectingHealth)
                .accessibilityLabel(Strings.connectHealthKit)
                .accessibilityValue(healthKitService.isAuthorized ? Strings.on : Strings.off)
                .accessibilityIdentifier("connectHealthKitButton")
            }
        } header: {
            Text(Strings.healthInsights)
        }
    }
}
