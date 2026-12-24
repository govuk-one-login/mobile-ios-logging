import Foundation
@testable import GAnalytics

final class MockCrashLogger: CrashLogger {
    struct MockCrash: @unchecked Sendable {
        let error: Error
        let params: [String: Any]?
        let collectionEnabled: Bool?
    }

    private let lock: NSLock
    private nonisolated(unsafe) var _isCollectionEnabled: Bool?
    var isCollectionEnabled: Bool? { lock.withLock { _isCollectionEnabled } }

    let loggedCrashes: AsyncStream<MockCrash>
    private let logCrashContinuation: AsyncStream<MockCrash>.Continuation
    
    func setCrashlyticsCollectionEnabled(_ value: Bool) {
        lock.withLock { _isCollectionEnabled = value }
    }

    func record(error: Error, userInfo: [String: Any]?) {
        let mockCrash = MockCrash(
            error: error,
            params: userInfo,
            collectionEnabled: isCollectionEnabled
        )

        logCrashContinuation.yield(mockCrash)
    }

    func finish() {
        logCrashContinuation.finish()
    }

    init() {
        lock = NSLock()
        _isCollectionEnabled = nil
        let (s, c) = AsyncStream<MockCrash>.makeStream()
        loggedCrashes = s
        logCrashContinuation = c
    }
}
