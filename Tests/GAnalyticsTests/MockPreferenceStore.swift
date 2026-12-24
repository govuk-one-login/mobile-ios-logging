import Foundation
import Logging

final class MockPreferenceStore: AnalyticsPreferenceStore {
    let lock = NSLock()
    private nonisolated(unsafe) var _subscribers = [AsyncStream<Bool>.Continuation]()
    var subscribers: [AsyncStream<Bool>.Continuation] { lock.withLock { _subscribers } }

    private nonisolated(unsafe) var _hasAcceptedAnalytics: Bool?
    var hasAcceptedAnalytics: Bool? {
        get { lock.withLock { _hasAcceptedAnalytics } }
        set { lock.withLock { _hasAcceptedAnalytics = newValue} }
    }

    func stream() -> AsyncStream<Bool> {
        lock.withLock {
            AsyncStream {
                _subscribers.append($0)
            }
        }
    }
}
