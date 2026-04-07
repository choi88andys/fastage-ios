//
//  StoreKitService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import StoreKit
import os

@MainActor
@Observable
final class StoreKitService: StoreKitServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "StoreKit")

    var products: [Product] = []
    var purchaseInProgress = false

    /// Actual subscription status from App Store.
    private(set) var _isPremium = false

    /// Effective premium status: dev override takes precedence when active.
    var isPremium: Bool {
        #if DEV_MODE
        return DevConfiguration.shared.premiumOverride ?? _isPremium
        #else
        return _isPremium
        #endif
    }

    nonisolated(unsafe) private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = listenForTransactions()
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: AppInfo.allProductIDs)
            products = storeProducts.sorted { $0.price < $1.price }
            logger.info("Loaded \(storeProducts.count) products")
        } catch {
            logger.error("Failed to load products: \(error.localizedDescription)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async throws -> Bool {
        purchaseInProgress = true
        defer { purchaseInProgress = false }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updatePremiumStatus()
            await transaction.finish()
            logger.info("Purchase successful: \(product.id)")
            return true

        case .userCancelled:
            logger.info("Purchase cancelled by user")
            return false

        case .pending:
            logger.info("Purchase pending")
            return false

        @unknown default:
            return false
        }
    }

    // MARK: - Restore

    func restorePurchases() async {
        try? await AppStore.sync()
        await updatePremiumStatus()
        logger.info("Purchases restored, premium: \(self.isPremium)")
    }

    // MARK: - Check Status

    func updatePremiumStatus() async {
        var hasPremium = false

        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                if AppInfo.ProductID.all.contains(transaction.productID) {
                    hasPremium = true
                }
            }
        }

        _isPremium = hasPremium
    }

    // MARK: - Private

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if let transaction = try? Self.verifyTransaction(result) {
                    await self?.updatePremiumStatus()
                    await transaction.finish()
                }
            }
        }
    }

    private nonisolated static func verifyTransaction<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    var weeklyProduct: Product? {
        products.first { $0.id == AppInfo.ProductID.weeklyPremium }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == AppInfo.ProductID.yearlyPremium }
    }

}

enum StoreError: Error {
    case failedVerification
}
