//
//  RootTabView.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    @State private var notificationService = NotificationService()
    @State private var storeKitService = StoreKitService()
    @State private var healthKitService = HealthKitService()
    @State private var liveActivityService = LiveActivityService()
    @State private var watchConnectivityService = WatchConnectivityService()
    @State private var timerViewModel: FastingTimerViewModel

    #if DEV_MODE
    private let screenshotScenario: ScreenshotSeeder.Scenario?
    @State private var didSeedScreenshot = false
    #endif

    init() {
        let notifService = NotificationService()
        let liveService = LiveActivityService()
        let watchService = WatchConnectivityService()
        _notificationService = State(initialValue: notifService)
        _liveActivityService = State(initialValue: liveService)
        _watchConnectivityService = State(initialValue: watchService)
        _timerViewModel = State(initialValue: FastingTimerViewModel(
            notificationService: notifService,
            watchConnectivityService: watchService,
            liveActivityService: liveService
        ))
        #if DEV_MODE
        self.screenshotScenario = nil
        #endif
    }

    #if DEV_MODE
    init(screenshotScenario: ScreenshotSeeder.Scenario) {
        let notifService = NotificationService()
        let liveService = LiveActivityService()
        let watchService = WatchConnectivityService()
        _notificationService = State(initialValue: notifService)
        _liveActivityService = State(initialValue: liveService)
        _watchConnectivityService = State(initialValue: watchService)
        _timerViewModel = State(initialValue: FastingTimerViewModel(
            notificationService: notifService,
            watchConnectivityService: watchService,
            liveActivityService: liveService
        ))
        self.screenshotScenario = screenshotScenario
    }
    #endif

    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView(
                viewModel: timerViewModel,
                storeKitService: storeKitService,
                healthKitService: healthKitService
            )
            .tabItem {
                Label(Strings.tabTimer, systemImage: DesignSystem.Icon.timer)
            }
            .tag(0)

            HistoryView()
                .tabItem {
                    Label(Strings.tabHistory, systemImage: DesignSystem.Icon.history)
                }
                .tag(1)

            StatisticsView(
                storeKitService: storeKitService,
                healthKitService: healthKitService
            )
            .tabItem {
                Label(Strings.tabStatistics, systemImage: DesignSystem.Icon.statistics)
            }
            .tag(2)

            SettingsView(
                timerViewModel: timerViewModel,
                storeKitService: storeKitService,
                healthKitService: healthKitService,
                notificationService: notificationService
            )
            .tabItem {
                Label(Strings.tabSettings, systemImage: DesignSystem.Icon.settings)
            }
            .tag(3)
        }
        .tint(DesignSystem.Colors.fastingActive)
        .task {
            #if DEV_MODE
            if screenshotScenario != nil { return }
            #endif

            async let notifCheck: () = notificationService.checkAuthorizationStatus()
            async let productLoad: () = storeKitService.loadProducts()
            let _ = await (notifCheck, productLoad)

            healthKitService.checkAuthorizationStatus()

            async let premiumCheck: () = storeKitService.updatePremiumStatus()
            async let healthFetch: () = {
                if await healthKitService.isAuthorized {
                    await healthKitService.fetchWeightData()
                    await healthKitService.fetchGlucoseData()
                    await healthKitService.startGlucoseMonitoring()
                }
            }()
            let _ = await (premiumCheck, healthFetch)
        }
        .onReceive(NotificationCenter.default.publisher(for: WatchConnectivityService.actionNotification)) { notification in
            guard let action = notification.userInfo?["action"] as? String else { return }
            switch action {
            case "start":
                let plan = notification.userInfo?["planRawValue"] as? String ?? "16:8"
                timerViewModel.handleWatchAction(.start(plan), modelContext: modelContext)
            case "stop":
                timerViewModel.handleWatchAction(.stop, modelContext: modelContext)
            default:
                break
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                timerViewModel.onForeground()
                timerViewModel.checkAutoComplete(modelContext: modelContext)
            }
        }
        #if DEV_MODE
        .onAppear {
            guard let scenario = screenshotScenario, !didSeedScreenshot else { return }
            didSeedScreenshot = true
            ScreenshotSeeder.seed(scenario, context: modelContext, healthKitService: healthKitService)
            let config = ScreenshotSeeder.config(for: scenario)
            selectedTab = config.targetTab
            timerViewModel.restoreState()
        }
        #endif
    }
}
