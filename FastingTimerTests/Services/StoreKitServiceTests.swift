//
//  StoreKitServiceTests.swift
//  FastingTimerTests
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("StoreKitService Tests")
@MainActor
struct StoreKitServiceTests {

    @Test("Product IDs are configured correctly")
    func productIDs() {
        #expect(AppInfo.ProductID.weeklyPremium == "com.andygile.fastingtimer.premium.weekly")
        #expect(AppInfo.ProductID.yearlyPremium == "com.andygile.fastingtimer.premium.yearly")
        #expect(AppInfo.ProductID.all.count == 2)
        #expect(AppInfo.ProductID.all.contains(AppInfo.ProductID.weeklyPremium))
        #expect(AppInfo.ProductID.all.contains(AppInfo.ProductID.yearlyPremium))
    }

    @Test("Initial state is not premium")
    func initialState() {
        let service = StoreKitService()
        #expect(service.isPremium == false)
        #expect(service.purchaseInProgress == false)
        #expect(service.products.isEmpty)
    }

    @Test("Weekly and yearly products are nil when products not loaded")
    func productsNotLoaded() {
        let service = StoreKitService()
        #expect(service.weeklyProduct == nil)
        #expect(service.yearlyProduct == nil)
    }

    @Test("StoreError has correct case")
    func storeError() {
        let error = StoreError.failedVerification
        #expect(error is StoreError)
    }

    @Test("Product IDs follow reverse-domain convention")
    func productIDConvention() {
        let bundlePrefix = "com.andygile.fastingtimer"
        for productID in AppInfo.ProductID.all {
            #expect(productID.hasPrefix(bundlePrefix))
        }
    }

    @Test("Weekly and yearly are distinct product IDs")
    func distinctProductIDs() {
        #expect(AppInfo.ProductID.weeklyPremium != AppInfo.ProductID.yearlyPremium)
    }
}

@Suite("SubscriptionViewModel Tests")
@MainActor
struct SubscriptionViewModelTests {

    @Test("Default selection is yearly")
    func defaultSelection() {
        let service = StoreKitService()
        let vm = SubscriptionViewModel(storeKitService: service)
        #expect(vm.selectedOption == .yearly)
    }

    @Test("Selected product is nil when products not loaded")
    func selectedProductNil() {
        let service = StoreKitService()
        let vm = SubscriptionViewModel(storeKitService: service)
        #expect(vm.selectedProduct == nil)
    }

    @Test("Error state is initially hidden")
    func errorStateHidden() {
        let service = StoreKitService()
        let vm = SubscriptionViewModel(storeKitService: service)
        #expect(vm.showError == false)
        #expect(vm.errorMessage == nil)
    }

    @Test("Can switch between weekly and yearly")
    func switchOptions() {
        let service = StoreKitService()
        let vm = SubscriptionViewModel(storeKitService: service)

        vm.selectedOption = .weekly
        #expect(vm.selectedOption == .weekly)

        vm.selectedOption = .yearly
        #expect(vm.selectedOption == .yearly)
    }
}
