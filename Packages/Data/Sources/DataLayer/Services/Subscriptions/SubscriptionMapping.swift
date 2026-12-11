import Domain
import Foundation

/// The parts of RevenueCat's entitlement the app needs; built from the SDK, tested without it.
struct EntitlementSnapshot: Equatable {
    let isActive: Bool
    let isTrial: Bool
    let expirationDate: Date?
}

enum TrialPeriodUnit: Sendable {
    case day
    case week
    case month
    case year
}

struct TrialPeriod: Equatable {
    let value: Int
    let unit: TrialPeriodUnit
}

/// The parts of a RevenueCat package the paywall needs.
struct PackageSnapshot: Equatable {
    enum Kind {
        case annual
        case weekly
        case other
    }

    let id: String
    let productID: String
    let kind: Kind
    let price: Decimal
    let currencyCode: String
    let displayPrice: String
    /// The product's introductory free trial, if it has one.
    let freeTrial: TrialPeriod?
    let isEligibleForTrial: Bool
}

enum SubscriptionMapping {
    /// - Parameter premium: the `premium` entitlement, active or not; `nil` if the user never had it.
    static func status(premium: EntitlementSnapshot?) -> SubscriptionStatus {
        guard let premium else { return .notSubscribed }
        guard premium.isActive else { return .expired }
        if premium.isTrial, let end = premium.expirationDate {
            return .trial(endsAt: end)
        }
        return .active(renewsAt: premium.expirationDate)
    }

    /// Only yearly and weekly packages are sold (analysis §11.1).
    static func offer(_ package: PackageSnapshot) -> SubscriptionOffer? {
        let period: SubscriptionOffer.Period
        switch package.kind {
        case .annual: period = .year
        case .weekly: period = .week
        case .other: return nil
        }
        return SubscriptionOffer(
            id: package.id,
            productID: package.productID,
            period: period,
            price: package.price,
            currencyCode: package.currencyCode,
            displayPrice: package.displayPrice,
            freeTrialDays: package.isEligibleForTrial ? package.freeTrial
                .map { days(value: $0.value, unit: $0.unit) } : nil
        )
    }

    static func days(value: Int, unit: TrialPeriodUnit) -> Int {
        switch unit {
        case .day: value
        case .week: value * 7
        case .month: value * 30
        case .year: value * 365
        }
    }
}
