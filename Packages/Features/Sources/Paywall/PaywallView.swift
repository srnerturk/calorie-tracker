import DesignSystem
import Domain
import SwiftUI

/// Legal pages linked from the paywall (App Store Guideline 3.1.2, analysis §11.4).
public struct PaywallLinks: Sendable {
    public let terms: URL
    public let privacy: URL

    public init(terms: URL, privacy: URL) {
        self.terms = terms
        self.privacy = privacy
    }
}

/// Analysis §11 (design 07). No close button: the paywall is hard and a hidden close is not used (§11.2).
public struct PaywallView: View {
    @State private var viewModel: PaywallViewModel
    private let links: PaywallLinks
    @Environment(\.locale) private var locale

    public init(viewModel: PaywallViewModel, links: PaywallLinks) {
        _viewModel = State(initialValue: viewModel)
        self.links = links
    }

    public var body: some View {
        VStack(spacing: 0) {
            switch viewModel.state {
            case .loading:
                ProgressView().tint(AppColor.accent.color).frame(maxHeight: .infinity)
            case .loadFailed:
                loadFailure
            case .loaded:
                loaded
            }
        }
        .padding(.horizontal, Spacing.onboardingScreenMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background.color.ignoresSafeArea())
        .foregroundStyle(AppColor.textPrimary.color)
        .task { await viewModel.load() }
        .alert(item: $viewModel.alert) { alert in
            Alert(title: alertTitle(alert), message: alertMessage(alert))
        }
    }

    private var loaded: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    Text("paywall.title", bundle: .module)
                        .typography(.title)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Spacing.xl)
                    PaywallFeatures()
                    if let timeline = viewModel.timeline {
                        PaywallTimelineCard(timeline: timeline)
                    }
                    VStack(spacing: Spacing.s) {
                        ForEach(viewModel.offers) { offer in
                            OfferCard(
                                offer: offer,
                                isSelected: offer == viewModel.selectedOffer,
                                action: { viewModel.select(offer) }
                            )
                        }
                    }
                    .padding(.top, Spacing.xs)
                }
                .padding(.bottom, Spacing.l)
            }
            .scrollBounceBehavior(.basedOnSize)
            purchaseButton
            renewalTerms
            footer
        }
    }

    private var purchaseButton: some View {
        Button { Task { await viewModel.purchase() } } label: {
            if viewModel.isBusy {
                ProgressView().tint(AppColor.onAccent.color)
            } else if viewModel.selectedOffer?.freeTrialDays != nil {
                Text("paywall.cta.trial", bundle: .module)
            } else {
                Text("paywall.cta.subscribe", bundle: .module)
            }
        }
        .buttonStyle(.primary)
        .disabled(viewModel.selectedOffer == nil || viewModel.isBusy)
    }

    @ViewBuilder
    private var renewalTerms: some View {
        if let offer = viewModel.selectedOffer {
            let price = OfferText.pricePerPeriod(offer)
            Group {
                if offer.freeTrialDays != nil {
                    Text("paywall.terms.trial \(price)", bundle: .module)
                } else {
                    Text("paywall.terms.paid \(price)", bundle: .module)
                }
            }
            .typography(.caption2)
            .foregroundStyle(AppColor.textSecondary.color)
            .multilineTextAlignment(.center)
            .padding(.top, Spacing.s)
        }
    }

    private var footer: some View {
        HStack(spacing: Spacing.xs) {
            Button { Task { await viewModel.restore() } } label: { Text("paywall.restore", bundle: .module) }
                .disabled(viewModel.isBusy)
            Text(verbatim: "·").accessibilityHidden(true)
            Link(destination: links.terms) { Text("paywall.terms", bundle: .module) }
            Text(verbatim: "·").accessibilityHidden(true)
            Link(destination: links.privacy) { Text("paywall.privacy", bundle: .module) }
        }
        .typography(.footnote)
        .foregroundStyle(AppColor.textSecondary.color)
        .tint(AppColor.textSecondary.color)
        .frame(minHeight: Layout.minTouchTarget)
    }

    private var loadFailure: some View {
        VStack(spacing: Spacing.m) {
            Text("paywall.loadFailed.title", bundle: .module).typography(.title2)
            Text("paywall.loadFailed.message", bundle: .module)
                .typography(.body)
                .foregroundStyle(AppColor.textSecondary.color)
            Button { Task { await viewModel.load() } } label: { Text("paywall.retry", bundle: .module) }
                .buttonStyle(.primary)
        }
        .multilineTextAlignment(.center)
        .frame(maxHeight: .infinity)
    }

    private func alertTitle(_ alert: PaywallViewModel.Alert) -> Text {
        switch alert {
        case .purchaseFailed: Text("paywall.alert.purchaseFailed.title", bundle: .module)
        case .nothingToRestore: Text("paywall.alert.nothingToRestore.title", bundle: .module)
        case .restoreFailed: Text("paywall.alert.restoreFailed.title", bundle: .module)
        }
    }

    private func alertMessage(_ alert: PaywallViewModel.Alert) -> Text {
        switch alert {
        case .purchaseFailed, .restoreFailed: Text("paywall.alert.tryAgain", bundle: .module)
        case .nothingToRestore: Text("paywall.alert.nothingToRestore.message", bundle: .module)
        }
    }
}

/// Price texts built from the store's localized price.
enum OfferText {
    /// "₺899,99/yıl".
    static func pricePerPeriod(_ offer: SubscriptionOffer) -> String {
        switch offer.period {
        case .year: String(localized: "paywall.price.perYear \(offer.displayPrice)", bundle: .module)
        case .week: String(localized: "paywall.price.perWeek \(offer.displayPrice)", bundle: .module)
        }
    }
}

private struct PaywallFeatures: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            row("camera.fill", color: .accent, background: .accentSoft, "paywall.feature.photo")
            row("chart.pie.fill", color: .protein, background: .proteinSoft, "paywall.feature.plan")
            row("drop.fill", color: .water, background: .waterSoft, "paywall.feature.tracking")
            row("bell.fill", color: .carbs, background: .carbsSoft, "paywall.feature.reminders")
        }
    }

    private func row(_ icon: String, color: AppColor, background: AppColor, _ key: LocalizedStringKey) -> some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: icon)
                .foregroundStyle(color.color)
                .frame(width: Layout.minTouchTarget, height: Layout.minTouchTarget)
                .background(background.color, in: RoundedRectangle(cornerRadius: Radius.small, style: .continuous))
                .accessibilityHidden(true)
            Text(key, bundle: .module).typography(.body, weight: .semibold)
        }
    }
}

/// "Today → reminder → charge" (analysis §11.1).
private struct PaywallTimelineCard: View {
    let timeline: PaywallTimeline

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            milestone(
                icon: "lock.open.fill",
                isFirst: true,
                isLast: false,
                title: Text("paywall.timeline.today", bundle: .module),
                detail: Text("paywall.timeline.today.detail", bundle: .module)
            )
            if let reminderDay = timeline.reminderDay {
                milestone(
                    icon: "bell.fill",
                    isFirst: false,
                    isLast: false,
                    title: Text("paywall.timeline.day \(reminderDay)", bundle: .module),
                    detail: Text("paywall.timeline.reminder.detail", bundle: .module)
                )
            }
            milestone(
                icon: "star.fill",
                isFirst: false,
                isLast: true,
                title: Text("paywall.timeline.day \(timeline.chargeDay)", bundle: .module),
                detail: Text("paywall.timeline.charge.detail", bundle: .module)
            )
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface.color, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .cardElevation()
    }

    private func milestone(icon: String, isFirst: Bool, isLast: Bool, title: Text, detail: Text) -> some View {
        HStack(alignment: .top, spacing: Spacing.s) {
            VStack(spacing: 0) {
                Image(systemName: icon)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle((isFirst ? AppColor.onAccent : AppColor.accent).color)
                    .frame(width: Layout.selectionIndicator, height: Layout.selectionIndicator)
                    .background((isFirst ? AppColor.accent : AppColor.accentSoft).color, in: Circle())
                if !isLast {
                    Rectangle()
                        .fill((isFirst ? AppColor.accent : AppColor.track).color)
                        .frame(width: SelectionLine.width)
                        .frame(minHeight: Spacing.l)
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.typography(.callout, weight: .bold)
                detail.typography(.subheadline).foregroundStyle(AppColor.textSecondary.color)
            }
            .padding(.bottom, isLast ? 0 : Spacing.s)
        }
        .accessibilityElement(children: .combine)
    }

    private enum SelectionLine {
        static let width: CGFloat = 3
    }
}

private struct OfferCard: View {
    let offer: SubscriptionOffer
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s) {
                SelectionIndicator(isSelected: isSelected)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title.typography(.headline)
                    subtitle
                        .typography(.footnote)
                        .foregroundStyle((isSelected ? AppColor.accentStrong : AppColor.textSecondary).color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .trailing, spacing: Spacing.xxs) {
                    Text(verbatim: headlinePrice).typography(.headline)
                    unitLabel.typography(.caption).foregroundStyle(AppColor.textSecondary.color)
                }
            }
            .foregroundStyle(AppColor.textPrimary.color)
            .padding(Spacing.m)
            .selectableCardBackground(isSelected: isSelected)
            .overlay(alignment: .topTrailing) {
                if offer.period == .year {
                    Text("paywall.offer.bestValue", bundle: .module)
                        .typography(.caption)
                        .foregroundStyle(AppColor.onAccent.color)
                        .padding(.horizontal, Spacing.xs)
                        .padding(.vertical, Spacing.xxs)
                        .background(AppColor.accent.color, in: RoundedRectangle(cornerRadius: Radius.badge))
                        .offset(x: -Spacing.m, y: -Spacing.s)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var title: Text {
        offer.period == .year ? Text("paywall.offer.yearly", bundle: .module) : Text(
            "paywall.offer.weekly",
            bundle: .module
        )
    }

    private var subtitle: Text {
        let price = OfferText.pricePerPeriod(offer)
        if let days = offer.freeTrialDays {
            return Text("paywall.offer.trial \(days) \(price)", bundle: .module)
        }
        return Text(verbatim: price)
    }

    /// Yearly shows its monthly equivalent (analysis §11.1); weekly its own price.
    private var headlinePrice: String {
        guard let monthly = offer.pricePerMonth else { return offer.displayPrice }
        return monthly.formatted(.currency(code: offer.currencyCode).locale(locale))
    }

    private var unitLabel: Text {
        offer.period == .year ? Text("paywall.offer.perMonth", bundle: .module) : Text(
            "paywall.offer.perWeek",
            bundle: .module
        )
    }
}
