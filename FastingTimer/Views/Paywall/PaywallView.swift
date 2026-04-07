//
//  PaywallView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    let storeKitService: any StoreKitServiceProtocol
    @State private var viewModel: SubscriptionViewModel

    @ScaledMetric(relativeTo: .largeTitle) private var headerIconSize: CGFloat = 48
    @ScaledMetric(relativeTo: .body) private var featureIconSize: CGFloat = 20

    init(storeKitService: any StoreKitServiceProtocol) {
        self.storeKitService = storeKitService
        _viewModel = State(initialValue: SubscriptionViewModel(storeKitService: storeKitService))
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: DesignSystem.Spacing.xxl) {
                    headerSection
                    featuresSection
                    pricingSection
                    subscribeButton
                    footerLinks
                }
                .padding(.horizontal, DesignSystem.Layout.screenPadding)
                .padding(.vertical, DesignSystem.Spacing.xxl)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: DesignSystem.Icon.xmark)
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                    }
                    .accessibilityLabel(Strings.cancel)
                }
            }
            .alert(Strings.error, isPresented: $viewModel.showError) {
                Button(Strings.ok) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: DesignSystem.Icon.crown)
                .font(.system(size: headerIconSize))
                .foregroundStyle(DesignSystem.Colors.premium)

            Text(Strings.paywallTitle)
                .font(DesignSystem.Typography.headline)
                .foregroundStyle(DesignSystem.Colors.textPrimary)

            Text(Strings.paywallSubtitle)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Features

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            featureRow(icon: DesignSystem.Icon.timer, text: Strings.paywallFeature1)
            featureRow(icon: DesignSystem.Icon.statistics, text: Strings.paywallFeature2)
            featureRow(icon: DesignSystem.Icon.flame, text: Strings.paywallFeature3)
            featureRow(icon: DesignSystem.Icon.bell, text: Strings.paywallFeature4)
            featureRow(icon: DesignSystem.Icon.heart, text: Strings.paywallFeature5)
            featureRow(icon: DesignSystem.Icon.appleWatch, text: Strings.paywallFeature6)
        }
        .padding(DesignSystem.Spacing.lg)
        .background(DesignSystem.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.card))
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: featureIconSize))
                .foregroundStyle(DesignSystem.Colors.premium)
                .frame(width: 28)

            Text(text)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textPrimary)
        }
    }

    // MARK: - Pricing

    private var pricingSection: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            PricingOptionButton(
                title: Strings.weekly,
                price: storeKitService.weeklyProduct?.displayPrice ?? "",
                isSelected: viewModel.selectedOption == .weekly
            ) {
                viewModel.selectedOption = .weekly
            }

            PricingOptionButton(
                title: Strings.yearly,
                price: storeKitService.yearlyProduct?.displayPrice ?? "",
                isSelected: viewModel.selectedOption == .yearly,
                badge: Strings.freeTrial
            ) {
                viewModel.selectedOption = .yearly
            }
        }
    }

    // MARK: - Subscribe Button

    private var subscribeButton: some View {
        Button {
            Task {
                let purchased = await viewModel.purchase()
                if purchased { dismiss() }
            }
        } label: {
            ZStack {
                Text(Strings.subscribe)
                    .font(DesignSystem.Component.StartButton.font)
                    .foregroundStyle(.white)
                    .opacity(storeKitService.purchaseInProgress ? 0 : 1)

                if storeKitService.purchaseInProgress {
                    ProgressView()
                        .tint(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: DesignSystem.Component.StartButton.height)
            .background(DesignSystem.Colors.premium)
            .clipShape(Capsule())
        }
        .disabled(storeKitService.purchaseInProgress)
    }

    // MARK: - Footer

    private var footerLinks: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            Button(Strings.restorePurchases) {
                Task { await viewModel.restore() }
            }
            .font(DesignSystem.Typography.caption)
            .foregroundStyle(DesignSystem.Colors.textSecondary)

            HStack(spacing: DesignSystem.Spacing.lg) {
                Link(Strings.termsOfService, destination: AppInfo.termsOfServiceURL)
                    .font(DesignSystem.Typography.small)
                Link(Strings.privacyPolicy, destination: AppInfo.privacyPolicyURL)
                    .font(DesignSystem.Typography.small)
            }
            .foregroundStyle(DesignSystem.Colors.textTertiary)
        }
    }
}
