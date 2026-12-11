import Domain
import Foundation
import RevenueCat

/// Subscriptions through RevenueCat (analysis §11.3). Call ``configure(apiKey:appUserID:)`` once at launch.
public struct RevenueCatSubscriptionService: SubscriptionService {
    public enum Failure: Error {
        /// The selected package is no longer in the current offering.
        case offerUnavailable
    }

    /// The single entitlement that unlocks the app (analysis §11.3).
    private static let entitlementID = "premium"

    public init() {}

    /// - Parameter appUserID: the anonymous installation identifier, shared with the backend.
    @MainActor
    public static func configure(apiKey: String, appUserID: String) {
        Purchases.configure(withAPIKey: apiKey, appUserID: appUserID)
    }

    public func status() async throws -> SubscriptionStatus {
        try await Self.status(from: Purchases.shared.customerInfo())
    }

    public func offers() async throws -> [SubscriptionOffer] {
        let packages = try await Purchases.shared.offerings().current?.availablePackages ?? []
        let eligibility = await Purchases.shared.checkTrialOrIntroDiscountEligibility(packages: packages)
        return packages.compactMap { package in
            SubscriptionMapping.offer(Self.snapshot(package, eligible: eligibility[package]?.status == .eligible))
        }
    }

    public func purchase(_ offer: SubscriptionOffer) async throws -> PurchaseOutcome {
        guard let package = try await Purchases.shared.offerings().current?.package(identifier: offer.id) else {
            throw Failure.offerUnavailable
        }
        do {
            let result = try await Purchases.shared.purchase(package: package)
            return result.userCancelled ? .cancelled : .purchased(Self.status(from: result.customerInfo))
        } catch ErrorCode.purchaseCancelledError {
            return .cancelled
        }
    }

    public func restore() async throws -> SubscriptionStatus {
        try await Self.status(from: Purchases.shared.restorePurchases())
    }

    private static func status(from info: CustomerInfo) -> SubscriptionStatus {
        SubscriptionMapping.status(premium: info.entitlements.all[entitlementID].map { entitlement in
            EntitlementSnapshot(
                isActive: entitlement.isActive,
                isTrial: entitlement.periodType == .trial,
                expirationDate: entitlement.expirationDate
            )
        })
    }

    private static func snapshot(_ package: Package, eligible: Bool) -> PackageSnapshot {
        let product = package.storeProduct
        let trial = product.introductoryDiscount.flatMap { discount -> TrialPeriod? in
            guard discount.paymentMode == .freeTrial else { return nil }
            return TrialPeriod(value: discount.subscriptionPeriod.value, unit: unit(discount.subscriptionPeriod.unit))
        }
        let kind: PackageSnapshot.Kind = switch package.packageType {
        case .annual: .annual
        case .weekly: .weekly
        default: .other
        }
        return PackageSnapshot(
            id: package.identifier,
            productID: product.productIdentifier,
            kind: kind,
            price: product.price,
            currencyCode: product.currencyCode ?? "",
            displayPrice: product.localizedPriceString,
            freeTrial: trial,
            isEligibleForTrial: eligible
        )
    }

    private static func unit(_ unit: SubscriptionPeriod.Unit) -> TrialPeriodUnit {
        switch unit {
        case .day: .day
        case .week: .week
        case .month: .month
        case .year: .year
        @unknown default: .day
        }
    }
}
