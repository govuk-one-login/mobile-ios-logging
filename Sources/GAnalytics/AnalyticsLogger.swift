import FirebaseAnalytics

protocol AnalyticsLogger: SendableMetatype {
    static func logEvent(_ name: String, parameters: [String: Any]?)
    
    static func setAnalyticsCollectionEnabled(_ value: Bool)
    static func resetAnalyticsData()
}

extension Analytics: AnalyticsLogger { }
