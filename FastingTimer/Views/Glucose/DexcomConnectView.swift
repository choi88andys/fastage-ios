//
//  DexcomConnectView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

/// OAuth connection + disconnect UI for Dexcom, gated behind CGM Pro subscription.
struct DexcomConnectView: View {
    let glucoseViewModel: GlucoseViewModel
    let storeKitService: StoreKitService
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            if !storeKitService.isPremium {
                glucosePrompt
            } else if glucoseViewModel.dexcomService.isConnected {
                connectedView
            } else {
                connectButton
            }
        }
        .alert(errorMessage, isPresented: $showError) {
            Button(Strings.ok, role: .cancel) {}
        }
    }

    private var glucosePrompt: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            Image(systemName: DesignSystem.Icon.dexcom)
                .font(.system(size: 28))
                .foregroundStyle(DesignSystem.Colors.glucose)

            Text(Strings.premiumRequired)
                .font(DesignSystem.Typography.caption)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(DesignSystem.Layout.cardPadding)
    }

    private var connectedView: some View {
        HStack {
            Image(systemName: DesignSystem.Icon.verified)
                .foregroundStyle(DesignSystem.Colors.fastingActive)

            Text(Strings.dexcomConnected)
                .font(DesignSystem.Typography.body)

            Spacer()

            Button(Strings.disconnectDexcom) {
                glucoseViewModel.dexcomService.disconnect()
            }
            .font(DesignSystem.Typography.caption)
            .foregroundStyle(DesignSystem.Colors.destructive)
        }
    }

    private var connectButton: some View {
        Button {
            Task {
                do {
                    try await glucoseViewModel.dexcomService.authenticate()
                } catch {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        } label: {
            HStack {
                Image(systemName: DesignSystem.Icon.dexcom)
                Text(Strings.connectDexcom)
            }
            .font(DesignSystem.Typography.buttonLabel)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.md)
            .background(DesignSystem.Colors.glucose)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.button))
        }
        .disabled(glucoseViewModel.dexcomService.isLoading)
        .overlay {
            if glucoseViewModel.dexcomService.isLoading {
                ProgressView()
            }
        }
    }
}
