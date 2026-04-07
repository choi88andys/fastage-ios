//
//  FastingTimerApp.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

@main
struct FastingTimerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var sharedModelContainer: ModelContainer = {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(
                for: schema,
                migrationPlan: FastingTimerMigrationPlan.self,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

struct ContentView: View {
    @AppStorage(AppInfo.UserDefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var showSplash = true

    #if DEV_MODE
    private var screenshotScenario: ScreenshotSeeder.Scenario? {
        let args = ProcessInfo.processInfo.arguments
        guard let idx = args.firstIndex(of: "-screenshotScenario"),
              idx + 1 < args.count else { return nil }
        return ScreenshotSeeder.Scenario(rawValue: args[idx + 1])
    }

    private var shouldShowSplash: Bool {
        showSplash && screenshotScenario == nil
    }
    #endif

    var body: some View {
        ZStack {
            #if DEV_MODE
            if let scenario = screenshotScenario {
                RootTabView(screenshotScenario: scenario)
            } else if hasCompletedOnboarding {
                RootTabView()
            } else {
                OnboardingView()
            }
            #else
            if hasCompletedOnboarding {
                RootTabView()
            } else {
                OnboardingView()
            }
            #endif

            #if DEV_MODE
            if shouldShowSplash {
                SplashView()
                    .transition(.opacity)
                    .task {
                        try? await Task.sleep(for: .seconds(1.5))
                        withAnimation { showSplash = false }
                    }
            }
            #else
            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .task {
                        try? await Task.sleep(for: .seconds(1.5))
                        withAnimation { showSplash = false }
                    }
            }
            #endif
        }
    }
}
