import Foundation

/// A package on the paywall, with the store's price (analysis §11.1). Prices are never written in the app.
public struct SubscriptionOffer: Identifiable, Equatable, Sendable {
    public enum Period: Sendable {
        case week
        case year
    }

    private static let monthsPerYear: Decimal = 12

    public let id: String
    public let productID: String
    public let period: Period
    public let price: Decimal
    public let currencyCode: String
    /// The store's localized price, e.g. "₺899,99".
    public let displayPrice: String
    /// `nil` when the product has no free trial or this user already used it.
    public let freeTrialDays: Int?

    public init(
        id: String,
        productID: String,
        period: Period,
        price: Decimal,
        currencyCode: String,
        displayPrice: String,
        freeTrialDays: Int?
    ) {
        self.id = id
        self.productID = productID
        self.period = period
        self.price = price
        self.currencyCode = currencyCode
        self.displayPrice = displayPrice
        self.freeTrialDays = freeTrialDays
    }

    /// Yearly price spread over twelve months, shown under the yearly package; rounded to cents.
    public var pricePerMonth: Decimal? {
        guard period == .year else { return nil }
        var monthly = price / Self.monthsPerYear
        var rounded = Decimal()
        NSDecimalRound(&rounded, &monthly, 2, .plain)
        return rounded
    }

    /// The yearly package is selected by default (analysis §11.1), otherwise the first one.
    public static func preselected(in offers: [SubscriptionOffer]) -> SubscriptionOffer? {
        offers.first { $0.period == .year } ?? offers.first
    }
}
