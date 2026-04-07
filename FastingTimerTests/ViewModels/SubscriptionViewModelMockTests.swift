//
//  SubscriptionViewModelMockTests.swift
//  FastingTimerTests
//
//  Tests using mock StoreKit service for SubscriptionViewModel.
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Testing
import Foundation
@testable import FastingTimer

@Suite("SubscriptionViewModel Mock Tests")
@MainActor
struct SubscriptionViewModelMockTests {

    private func makeVM() -> (SubscriptionViewModel, MockStoreKitService) {
        let storeKit = MockStoreKitService()
        let vm = SubscriptionViewModel(storeKitService: storeKit)
        return (vm, storeKit)
    }

    @Test("Default selection is yearly")
    func defaultSelection() {
        let (vm, _) = makeVM()
        #expect(vm.selectedOption == .yearly)
    }

    @Test("Selected product returns nil when no products loaded")
    func selectedProductNilWithoutProducts() {
        let (vm, _) = makeVM()
        #expect(vm.selectedProduct == nil)
    }

    @Test("Error state starts clean")
    func errorStateClean() {
        let (vm, _) = makeVM()
        #expect(vm.errorMessage == nil)
        #expect(!vm.showError)
    }

    @Test("Purchase returns false when no product selected")
    func purchaseNoProduct() async {
        let (vm, storeKit) = makeVM()
        let result = await vm.purchase()
        #expect(!result)
        #expect(!storeKit.purchaseCalled)
    }

    @Test("Restore calls service restorePurchases")
    func restoreCallsService() async {
        let (vm, storeKit) = makeVM()
        await vm.restore()
        #expect(storeKit.restoreCalled)
    }
}
