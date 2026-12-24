import Foundation
import Logging

struct MockScreen: Equatable {
    let name: String
    let `class`: String
}

struct MockScreenEvent {
    let screen: MockScreen
    let paramaters: [String: any Sendable]
}

struct MockLogEvent {
    let event: LoggableEvent
    let parameters: [String: any Sendable]
}

struct MockLoggingService: AnalyticsService {
    let analyticsPreferenceStore: any Logging.AnalyticsPreferenceStore = UserDefaultsPreferenceStore()
    
    var additionalParameters: [String: any Sendable] = [:]

    let screensVisited: AsyncStream<MockScreenEvent>
    private let screensVisitedContinuation: AsyncStream<MockScreenEvent>.Continuation
    let eventsLogged: AsyncStream<MockLogEvent>
    private let eventsLoggedContinuation: AsyncStream<MockLogEvent>.Continuation

    func logCrash(_ crash: any Error) {}
    func logCrash(_ crash: NSError) { }
    func grantAnalyticsPermission() { }
    func denyAnalyticsPermission() { }
    
    func addingAdditionalParameters(_ additionalParameters: [String: any Sendable]) -> Self {
        self
    }
    
    func trackScreen(_ screen: any LoggableScreen, parameters: [String: any Sendable]) {
        let mockScreen = MockScreen(name: screen.name, class: screen.type.description )
        let mockEvent = MockScreenEvent(screen: mockScreen, paramaters: parameters)

        screensVisitedContinuation.yield(mockEvent)
    }
    
    func logEvent(_ event: LoggableEvent, parameters: [String: any Sendable]) {
        let mockLogEvent = MockLogEvent(event: event, parameters: parameters)

        eventsLoggedContinuation.yield(mockLogEvent)
    }

    func finish() {
        screensVisitedContinuation.finish()
        eventsLoggedContinuation.finish()
    }

    init() {
        let (sv, svc) = AsyncStream<MockScreenEvent>.makeStream()
        let (el, elc) = AsyncStream<MockLogEvent>.makeStream()

        screensVisited = sv
        screensVisitedContinuation = svc
        eventsLogged = el
        eventsLoggedContinuation = elc
    }
}
