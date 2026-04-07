//
//  SplashView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var showContent = false

    @ScaledMetric(relativeTo: .largeTitle) private var iconSize: CGFloat = 80
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 36

    var body: some View {
        ZStack {
            Color(red: 0.051, green: 0.118, blue: 0.176)
                .ignoresSafeArea()

            VStack(spacing: DesignSystem.Spacing.lg) {
                appIconImage
                    .scaleEffect(isAnimating ? 1.0 : 0.5)
                    .opacity(isAnimating ? 1.0 : 0.0)

                Text("Fastage")
                    .font(.system(size: titleSize, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .opacity(isAnimating ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showContent = true
                }
            }
        }
        .opacity(showContent ? 0.0 : 1.0)
        .allowsHitTesting(!showContent)
    }

    // MARK: - App Icon

    private var appIconImage: some View {
        Group {
            if let uiImage = Self.loadAppIcon() {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                Image(systemName: DesignSystem.Icon.moon)
                    .font(.system(size: iconSize, weight: .light))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: iconSize, height: iconSize)
        .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.2237, style: .continuous))
        .accessibilityHidden(true)
    }

    /// Loads the app icon from CFBundleIcons (appiconset is not in Assets.car).
    private static func loadAppIcon() -> UIImage? {
        guard let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
              let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let files = primary["CFBundleIconFiles"] as? [String],
              let name = files.last else {
            return nil
        }
        return UIImage(named: name)
    }
}
