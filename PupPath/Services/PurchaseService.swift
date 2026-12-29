import Foundation
import RevenueCat
import StoreKit

struct PaywallPlan: Identifiable, Equatable {
    var id: String
    var titleKey: String
    var priceText: String
    var periodKey: String
    var trialText: String?
    var isBestValue: Bool
}

@MainActor
@Observable
final class PurchaseService {
    var isPro = false
    var plans: [PaywallPlan] = []
    var isLoading = false
    var statusMessage: String?
    var usesRevenueCat = false

    private var packagesByID: [String: Package] = [:]
    private var storeProducts: [String: Product] = [:]

    func start() async {
        let key = Bundle.main.object(forInfoDictionaryKey: "RC_API_KEY") as? String ?? ""
        if key.hasPrefix("appl_") {
            Purchases.logLevel = .warn
            Purchases.configure(withAPIKey: key)
            usesRevenueCat = true
        }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        if usesRevenueCat {
            await refreshRevenueCat()
        } else {
            await refreshStoreKit()
        }
    }

    func purchase(planID: String) async -> Bool {
        statusMessage = nil
        if usesRevenueCat, let package = packagesByID[planID] {
            return await purchaseRevenueCat(package)
        }
        if let product = storeProducts[planID] {
            return await purchaseStoreKit(product)
        }
        statusMessage = String(localized: "paywall.unavailable")
        return false
    }

    func restore() async {
        statusMessage = nil
        if usesRevenueCat {
            do {
                let info = try await Purchases.shared.restorePurchases()
                isPro = info.entitlements[AppBrand.entitlementID]?.isActive == true
                statusMessage = isPro ? String(localized: "paywall.restored") : String(localized: "paywall.nothing")
            } catch {
                statusMessage = String(localized: "paywall.restoreFailed")
            }
            return
        }
        do {
            try await AppStore.sync()
            await refreshStoreKit()
            statusMessage = isPro ? String(localized: "paywall.restored") : String(localized: "paywall.nothing")
        } catch {
            statusMessage = String(localized: "paywall.restoreFailed")
        }
    }

    private func refreshRevenueCat() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            isPro = info.entitlements[AppBrand.entitlementID]?.isActive == true
            let offerings = try await Purchases.shared.offerings()
            let packages = offerings.current?.availablePackages ?? []
            packagesByID = Dictionary(uniqueKeysWithValues: packages.map { ($0.storeProduct.productIdentifier, $0) })
            let ids = packages.map(\.storeProduct.productIdentifier)
            let eligibility = await Purchases.shared.checkTrialOrIntroDiscountEligibility(productIdentifiers: ids)
            plans = packages.compactMap { package in
                let product = package.storeProduct
                let eligible = eligibility[product.productIdentifier]?.status == .eligible
                return makePlan(
                    id: product.productIdentifier,
                    price: product.localizedPriceString,
                    trial: eligible ? trialText(from: product) : nil
                )
            }
            if plans.isEmpty {
                await refreshStoreKit()
            }
        } catch {
            await refreshStoreKit()
        }
    }

    private func refreshStoreKit() async {
        let ids = [AppBrand.weeklyProductID, AppBrand.yearlyProductID, AppBrand.lifetimeProductID]
        do {
            let products = try await Product.products(for: ids)
            storeProducts = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
            var entitled = false
            for await result in Transaction.currentEntitlements {
                if case .verified(let transaction) = result, ids.contains(transaction.productID) {
                    entitled = true
                }
            }
            if !usesRevenueCat {
                isPro = entitled
            }
            plans = products.compactMap { product in
                makePlan(id: product.id, price: product.displayPrice, trial: storeKitTrial(product))
            }
            .sorted { lhs, rhs in
                order(lhs.id) < order(rhs.id)
            }
        } catch {
            plans = []
        }
    }

    private func purchaseRevenueCat(_ package: Package) async -> Bool {
        await withCheckedContinuation { continuation in
            Purchases.shared.purchase(package: package) { _, info, error, cancelled in
                Task { @MainActor in
                    if cancelled {
                        continuation.resume(returning: false)
                        return
                    }
                    if error != nil {
                        self.statusMessage = String(localized: "paywall.purchaseFailed")
                        continuation.resume(returning: false)
                        return
                    }
                    self.isPro = info?.entitlements[AppBrand.entitlementID]?.isActive == true
                    continuation.resume(returning: self.isPro)
                }
            }
        }
    }

    private func purchaseStoreKit(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    isPro = true
                    return true
                }
                return false
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            statusMessage = String(localized: "paywall.purchaseFailed")
            return false
        }
    }

    private func makePlan(id: String, price: String, trial: String?) -> PaywallPlan? {
        switch id {
        case AppBrand.weeklyProductID:
            return PaywallPlan(id: id, titleKey: "paywall.weekly", priceText: price, periodKey: "paywall.perWeek", trialText: trial, isBestValue: false)
        case AppBrand.yearlyProductID:
            return PaywallPlan(id: id, titleKey: "paywall.yearly", priceText: price, periodKey: "paywall.perYear", trialText: trial, isBestValue: true)
        case AppBrand.lifetimeProductID:
            return PaywallPlan(id: id, titleKey: "paywall.lifetime", priceText: price, periodKey: "paywall.once", trialText: nil, isBestValue: false)
        default:
            return nil
        }
    }

    private func trialText(from product: StoreProduct) -> String? {
        guard let discount = product.introductoryDiscount, discount.paymentMode == .freeTrial else { return nil }
        return String(localized: "paywall.trial")
    }

    private func storeKitTrial(_ product: Product) -> String? {
        guard let offer = product.subscription?.introductoryOffer, offer.paymentMode == .freeTrial else { return nil }
        return String(localized: "paywall.trial")
    }

    private func order(_ id: String) -> Int {
        switch id {
        case AppBrand.yearlyProductID: return 0
        case AppBrand.weeklyProductID: return 1
        default: return 2
        }
    }
}
