//
//  SubscriptionViewModel.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import StoreKit

@MainActor
@Observable
final class SubscriptionViewModel {
    enum SelectedOption {
        case weekly
        case yearly
    }

    var selectedOption: SelectedOption = .yearly
    var errorMessage: String?
    var showError = false

    let storeKitService: any StoreKitServiceProtocol

    init(storeKitService: any StoreKitServiceProtocol) {
        self.storeKitService = storeKitService
    }

    var selectedProduct: Product? {
        switch selectedOption {
        case .weekly: return storeKitService.weeklyProduct
        case .yearly: return storeKitService.yearlyProduct
        }
    }

    func purchase() async -> Bool {
        guard let product = selectedProduct else { return false }

        do {
            let success = try await storeKitService.purchase(product)
            if success {
                HapticService.notification(.success)
            }
            return success
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticService.notification(.error)
            return false
        }
    }

    func restore() async {
        await storeKitService.restorePurchases()
        HapticService.notification(.success)
    }
}
