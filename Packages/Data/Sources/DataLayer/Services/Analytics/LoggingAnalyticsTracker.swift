import Domain
import OSLog

/// Writes analytics events to the device log until an analytics tool is chosen (analysis §20).
public struct LoggingAnalyticsTracker: AnalyticsTracker {
    private let logger = Logger(subsystem: "CalorieTracker", category: "analytics")

    public init() {}

    public func track(_ event: AnalyticsEvent) {
        let properties = event.properties.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
        logger.info("\(event.name, privacy: .public) \(properties.joined(separator: " "), privacy: .public)")
    }
}
