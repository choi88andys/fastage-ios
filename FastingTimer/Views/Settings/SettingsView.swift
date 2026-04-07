//
//  SettingsView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct SettingsView: View {
    @Bindable var timerViewModel: FastingTimerViewModel
    let storeKitService: StoreKitService
    let healthKitService: HealthKitService
    let notificationService: NotificationService
    @State private var showPaywall = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            List {
                planSection
                notificationSection
                SettingsPremiumSection(
                    storeKitService: storeKitService,
                    healthKitService: healthKitService,
                    showPaywall: $showPaywall
                )
                privacySection
                aboutSection
                #if DEV_MODE
                devToolsSection
                #endif
            }
            .navigationTitle(Strings.settings)
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPaywall) {
                PaywallView(storeKitService: storeKitService)
            }
            .task {
                healthKitService.checkAuthorizationStatus()
            }
        }
    }

    // MARK: - Plan Section

    private var planSection: some View {
        Section(Strings.fastingPlan) {
            ForEach(FastingPlan.allCases) { plan in
                Button {
                    if plan.requiresPremium && !storeKitService.isPremium {
                        showPaywall = true
                    } else {
                        timerViewModel.selectPlan(plan)
                    }
                } label: {
                    HStack {
                        Text(plan.displayName)
                            .foregroundStyle(DesignSystem.Colors.textPrimary)

                        if plan.requiresPremium && !storeKitService.isPremium {
                            PremiumBadgeView()
                        }

                        Spacer()

                        if timerViewModel.selectedPlan == plan {
                            Image(systemName: DesignSystem.Icon.checkmark)
                                .foregroundStyle(DesignSystem.Colors.fastingActive)
                        }
                    }
                }
                .disabled(timerViewModel.isFasting)
                .accessibilityLabel(plan.displayName)
                .accessibilityAddTraits(timerViewModel.selectedPlan == plan ? .isSelected : [])
            }
        }
    }

    // MARK: - Notification Section

    private var notificationSection: some View {
        Section(Strings.notifications) {
            HStack {
                Image(systemName: notificationService.isAuthorized
                      ? DesignSystem.Icon.bell
                      : DesignSystem.Icon.bellSlash)
                    .foregroundStyle(
                        notificationService.isAuthorized
                            ? DesignSystem.Colors.fastingActive
                            : DesignSystem.Colors.textSecondary
                    )

                Text(Strings.notifications)

                Spacer()

                Text(notificationService.isAuthorized ? Strings.on : Strings.off)
                    .font(DesignSystem.Typography.caption)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }
        }
    }

    // MARK: - Privacy Section

    private var privacySection: some View {
        Section {
            privacyRow(icon: DesignSystem.Icon.noAccount, text: Strings.privacyNoAccount)
            privacyRow(icon: DesignSystem.Icon.noTracking, text: Strings.privacyNoTracking)
            privacyRow(icon: DesignSystem.Icon.localStorage, text: Strings.privacyLocalData)
            privacyRow(icon: DesignSystem.Icon.noAds, text: Strings.privacyNoAds)
        } header: {
            Text(Strings.privacyTitle)
        }
    }

    private func privacyRow(icon: String, text: String) -> some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: icon)
                .foregroundStyle(DesignSystem.Colors.fastingActive)
                .frame(width: 24)
            Text(text)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
        }
    }

    // MARK: - Dev Tools Section (DEBUG only)

    #if DEV_MODE
    private var devToolsSection: some View {
        Section {
            NavigationLink {
                DevToolsView(
                    storeKitService: storeKitService,
                    healthKitService: healthKitService,
                    timerViewModel: timerViewModel
                )
            } label: {
                HStack {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .foregroundStyle(.orange)
                    Text("Dev Tools")
                        .foregroundStyle(DesignSystem.Colors.textPrimary)
                    Spacer()
                    Text("DEBUG")
                        .font(.caption2)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.orange)
                        .clipShape(Capsule())
                }
            }
        } header: {
            Text("Developer")
        }
    }
    #endif

    // MARK: - About Section

    private var aboutSection: some View {
        Section {
            HStack {
                Text(Strings.version)
                Spacer()
                Text(appVersion)
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }

            Text(Strings.healthDisclaimer)
                .font(.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
        }
    }
}
