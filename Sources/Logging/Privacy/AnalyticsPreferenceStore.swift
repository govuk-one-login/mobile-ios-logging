import Foundation

public protocol AnalyticsPreferenceStore: Sendable {
    var hasAcceptedAnalytics: Bool? { get set }
    func stream() -> AsyncStream<Bool>
}

public final class UserDefaultsPreferenceStore: AnalyticsPreferenceStore {
    // UserDefaults is thread-safe, so it is read and written directly.
    // No lock is held during UserDefaults I/O: it posts didChangeNotification
    // synchronously on the writing thread, and an observer that calls back
    // into this store must not find a lock or queue already held.
    nonisolated(unsafe) private let defaults: UserDefaults
    // Guarded by `lock`.
    nonisolated(unsafe) private var subscribers = [AsyncStream<Bool>.Continuation]()
    private let lock = NSLock()
    
    init(defaults: UserDefaults) {
        self.defaults = defaults
        
        // Should this be replaces by a key value observation on the
        // actual value? This fires if an unrelated UserDefaults
        // value is updated.
        // Martin Nygren, December 2026
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(valueDidChange),
            name: UserDefaults.didChangeNotification,
            object: nil
        )
    }
    
    public var hasAcceptedAnalytics: Bool? {
        get { readValue() }
        set { writeValue(newValue) }
    }
    
    public convenience init() {
        self.init(defaults: .standard)
    }
    
    public func stream() -> AsyncStream<Bool> {
        let (stream, subscriber) = AsyncStream.makeStream(of: Bool.self)
        lock.withLock { subscribers.append(subscriber) }
        return stream
    }
    
    @objc private func valueDidChange() {
        guard let newValue = readValue() else { return }
        
        // Yield outside the lock, so a consumer can't re-enter it.
        let subscribers = lock.withLock { self.subscribers }
        subscribers.forEach {
            $0.yield(newValue)
        }
    }
    
    private func readValue() -> Bool? {
        guard defaults.bool(forKey: DefaultsKey.hasAskedForAnalyticsPermissions.rawValue) else {
            return nil
        }
        return defaults.bool(forKey: DefaultsKey.hasAcceptedAnalytics.rawValue)
    }
    
    private func writeValue(_ newValue: Bool?) {
        if let newValue {
            defaults.set(true, forKey: DefaultsKey.hasAskedForAnalyticsPermissions.rawValue)
            defaults.set(newValue, forKey: DefaultsKey.hasAcceptedAnalytics.rawValue)
        } else {
            defaults.set(false, forKey: DefaultsKey.hasAskedForAnalyticsPermissions.rawValue)
            defaults.set(false, forKey: DefaultsKey.hasAcceptedAnalytics.rawValue)
        }
    }
    
    private enum DefaultsKey: String {
        case hasAskedForAnalyticsPermissions
        case hasAcceptedAnalytics
    }
}
