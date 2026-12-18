@testable import GAnalytics
import Foundation

final class MockAnalyticsLogger: AnalyticsLogger {
    struct Event: Equatable {
        let name: String
        let parameters: [String: String]
    }

    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var _events: [Event] = []
        var events: [Event] {
            get { lock.withLock { _events } }
            set { lock.withLock { _events = newValue} }
        }

        private var _didResetAnalyticsData: Bool = false
        var didResetAnalyticsData: Bool {
            get { lock.withLock { _didResetAnalyticsData } }
            set { lock.withLock { _didResetAnalyticsData = newValue} }
        }
        private var _isAnalyticsCollectionEnabled: Bool?
        var isAnalyticsCollectionEnabled: Bool? {
            get { lock.withLock { _isAnalyticsCollectionEnabled } }
            set { lock.withLock { _isAnalyticsCollectionEnabled = newValue} }
        }

        func reset() {
            lock.withLock {
                _events = []
                _didResetAnalyticsData = false
                _isAnalyticsCollectionEnabled = nil
            }
        }
    }

    @TaskLocal static var state = State()

    static func logEvent(_ name: String, parameters: [String: Any]?) {
        guard let parameters = parameters as? [String: String] else {
            preconditionFailure("Expected parameters dictionary to contain String values only.")
        }
        state.events.append(Event(name: name, parameters: parameters))
    }
    
    static func setAnalyticsCollectionEnabled(_ value: Bool) {
        state.isAnalyticsCollectionEnabled = value
    }
    
    static func resetAnalyticsData() {
        state.didResetAnalyticsData = true
    }
    
    static func reset() {
        state.reset()
    }
}
