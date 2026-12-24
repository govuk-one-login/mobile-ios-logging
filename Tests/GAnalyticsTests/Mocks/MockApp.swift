import Foundation
@testable import GAnalytics

final class MockApp: AnalyticsApp {
    final class State: @unchecked Sendable {
        let lock = NSLock()
        var _calledConfigure = false
        var calledConfigure: Bool {
            get { lock.withLock { _calledConfigure } }
            set { lock.withLock { _calledConfigure = newValue } }
        }
    }

    @TaskLocal static var state = State()

    static func configure() {
        state.calledConfigure = true
    }
    
    static func reset() {
        state.calledConfigure = false
    }
}
