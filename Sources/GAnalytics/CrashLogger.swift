import FirebaseCrashlytics

protocol CrashLogger: Sendable {
    func record(error: Error, userInfo: [String: Any]?)
    func setCrashlyticsCollectionEnabled(_ value: Bool)
}

// This is safe with the current implementation of record and
// setCrashlyticsCollectionEnabled but there is no official
// guarantee that Crashlytics is thread safe.
// Martin Nygren, December 2026
extension Crashlytics: @retroactive @unchecked Sendable { }
extension Crashlytics: CrashLogger {}
