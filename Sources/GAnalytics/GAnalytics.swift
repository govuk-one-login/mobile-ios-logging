import Firebase
import FirebaseAnalytics
import FirebaseCrashlytics
import Logging

@available(*, deprecated, renamed: "GAnalytics")
public typealias GAnalyticsV2 = GAnalytics

/// GAnalytics
///
/// An abstraction class for bringing Google Analytics (Firebase and Crashlytics) into the app from the Firebase package.
/// To provide user-specific insights for logging app metrics and performance.
public struct GAnalytics: Sendable {
    nonisolated(unsafe) static var analyticsApp: AnalyticsApp.Type = FirebaseApp.self
    public let analyticsPreferenceStore: AnalyticsPreferenceStore
    nonisolated(unsafe) private let analyticsLogger: AnalyticsLogger.Type
    private let crashLogger: CrashLogger
    private let workQueue = DispatchQueue(label: "ganalytics-work-queue")
    
    /// Additional parameters for the application
    private var _additionalParameters = [String: any Sendable]()
    public var additionalParameters: [String: any Sendable] {
        get { workQueue.sync { _additionalParameters } }
        set { workQueue.sync { _additionalParameters = newValue } }
    }
    
    init(analyticsPreferenceStore: AnalyticsPreferenceStore,
         analyticsLogger: AnalyticsLogger.Type,
         crashLogger: CrashLogger) {
        self.analyticsPreferenceStore = analyticsPreferenceStore
        self.analyticsLogger = analyticsLogger
        self.crashLogger = crashLogger
        
        crashLogger.setCrashlyticsCollectionEnabled(true)
    }
    
    public init(analyticsPreferenceStore: AnalyticsPreferenceStore) {
        self.init(analyticsPreferenceStore: analyticsPreferenceStore,
                  analyticsLogger: Analytics.self,
                  crashLogger: Crashlytics.crashlytics())
    }
    
    /// Initialises the Firebase instance when launching the app.
    public static func configure() {
        analyticsApp.configure()
    }
    
    /// Activates subscription to preference store events and updates based on existing preference.
    public func activate() {
        subscribeToPreferenceStore()
        updateAnalyticsPreference(analyticsPreferenceStore.hasAcceptedAnalytics)
    }
    
    private func subscribeToPreferenceStore() {
        Task {
            for await value in analyticsPreferenceStore.stream() {
                updateAnalyticsPreference(value)
            }
        }
    }
    
    private func updateAnalyticsPreference(_ preference: Bool?) {
        switch preference {
        case true:
            grantAnalyticsPermission()
        default:
            denyAnalyticsPermission()
        }
    }
    
    /// Merging `parameters` dictionary parameter with `additionalParameters` property
    private func mergeAdditionalParameters(_ parameters: [String: any Sendable]) -> [String: any Sendable] {
        workQueue.sync {
            _additionalParameters.merging(parameters) { lhs, _ in
                lhs
            }
        }
    }
}

extension GAnalytics: AnalyticsService {
    public func addingAdditionalParameters(
      _ additionalParameters: [String: any Sendable]
    ) -> Self {
        var newCopy = self
        newCopy.additionalParameters = self.mergeAdditionalParameters(additionalParameters)
        return newCopy
    }
    
    public func trackScreen(_ screen: any LoggableScreen,
                            parameters params: [String: any Sendable]) {
        var parameters = mergeAdditionalParameters(params)
        
        parameters[AnalyticsParameterScreenName] = screen.name
        parameters[AnalyticsParameterScreenClass] = screen.type.description

        workQueue.sync {
            analyticsLogger.logEvent(AnalyticsEventScreenView,
                                     parameters: parameters)
        }
    }
    
    /// Logs events accepting the event name and parameters in Firebase package.
    public func logEvent(_ event: LoggableEvent, parameters params: [String: any Sendable]) {
        let parameters = mergeAdditionalParameters(params)

        workQueue.sync {
            analyticsLogger.logEvent(event.name, parameters: parameters)
        }
    }
    
    /// Logs crashes accepting an error in Firebase package.
    public func logCrash(_ error: NSError) {
        crashLogger.record(error: error, userInfo: nil)
    }
    
    public func logCrash(_ crash: Error) {
        let errorUserInfo = (crash as? CustomNSError)?.errorUserInfo ?? [:]
        let localParams: [String: Any] = additionalParameters

        let paramsToLog = localParams.merging(errorUserInfo) { lhs, _ in
            lhs
        }

        crashLogger.record(error: crash, userInfo: paramsToLog)
    }
    
    /// Granting analytics and crashlytics permissions in Firebase package.
    func grantAnalyticsPermission() {
        analyticsLogger.setAnalyticsCollectionEnabled(true)
    }
    
    /// Denying analytics and crashlytics permissions in Firebase package.
    func denyAnalyticsPermission() {
        analyticsLogger.setAnalyticsCollectionEnabled(false)
        analyticsLogger.resetAnalyticsData()
    }
}
