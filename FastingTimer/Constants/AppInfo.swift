//
//  AppInfo.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

enum AppInfo {
    static let bundleIdentifier = "com.andygile.fastingtimer"
    static let widgetBundleIdentifier = "com.andygile.fastingtimer.widget"
    static let watchBundleIdentifier = "com.andygile.fastingtimer.watchkitapp"

    enum ProductID {
        static let weeklyPremium = "com.andygile.fastingtimer.premium.weekly"
        static let yearlyPremium = "com.andygile.fastingtimer.premium.yearly"

        static let all: [String] = [weeklyPremium, yearlyPremium]
    }

    static let allProductIDs: [String] = ProductID.all

    // WHY: Client credentials loaded from build configuration to prevent
    // hardcoding secrets in source. Set DEXCOM_CLIENT_ID / DEXCOM_CLIENT_SECRET
    // in Xcode scheme environment or xcconfig. Placeholders used as fallback
    // until Dexcom developer portal approval is complete.
    // Production deployment should use a backend proxy for client_secret exchange.
    enum DexcomAPI {
        static let clientID: String = {
            if let envValue = Bundle.main.infoDictionary?["DEXCOM_CLIENT_ID"] as? String,
               !envValue.isEmpty, envValue != "$(DEXCOM_CLIENT_ID)" {
                return envValue
            }
            return "YOUR_CLIENT_ID"
        }()
        static let clientSecret: String = {
            if let envValue = Bundle.main.infoDictionary?["DEXCOM_CLIENT_SECRET"] as? String,
               !envValue.isEmpty, envValue != "$(DEXCOM_CLIENT_SECRET)" {
                return envValue
            }
            return "YOUR_CLIENT_SECRET"
        }()
        static let redirectURI = "fastingtimer://dexcom/callback"
        static let sandboxBaseURL = "https://sandbox-api.dexcom.com"
        static let productionBaseURL = "https://api.dexcom.com"
        static let loginPath = "/v3/oauth2/login"
        static let tokenPath = "/v3/oauth2/token"
        static let scope = "offline_access"
    }

    static let termsOfServiceURL = URL(string: "https://andygile.com/fastingtimer/legal/")!
    static let privacyPolicyURL = URL(string: "https://andygile.com/fastingtimer/legal/")!
    static let supportURL = URL(string: "https://andygile.com/support/")!
    static let appURL = URL(string: "https://andygile.com/fastingtimer/")!
    static let supportEmail = "andy@andygile.com"

    enum UserDefaultsKey {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let selectedPlan = "selectedPlan"
        static let notificationsEnabled = "notificationsEnabled"
        static let healthKitEnabled = "healthKitEnabled"
        static let dexcomConnected = "dexcomConnected"
    }
}
