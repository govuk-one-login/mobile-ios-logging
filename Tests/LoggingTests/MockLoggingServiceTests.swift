@testable import Logging
import XCTest

final class MockLoggingServiceTests: XCTestCase {
    enum TestScreenType: String, ScreenType, CustomStringConvertible {
        case welcome = "WELCOME_SCREEN"
        
        var name: String { rawValue }
        var description: String { rawValue }
    }
    
    struct TestScreen: LoggableScreen {
        let name: String = "Welcome to GOV.UK One Login"
        let type: TestScreenType = .welcome
    }

    func testAnalyticsService() async {
        let service = MockLoggingService()
        service.logEvent(MockAnalyticsEvent.completedIDCheck, parameters: ["key": "value"])
        service.trackScreen(TestScreen(), parameters: [:])
        service.logEvent(MockAnalyticsEvent.completedIDCheck)
        service.trackScreen(TestScreen(), parameters: [:])
        service.finish()

        var eventsLogged: [MockLogEvent] = []
        for await event in service.eventsLogged {
            eventsLogged.append(event)
        }
        var screensVisited: [MockScreenEvent] = []
        for await screen in service.screensVisited {
            screensVisited.append(screen)
        }

        XCTAssertEqual(screensVisited.count, 2)
        XCTAssertEqual(eventsLogged.count, 2)
        guard eventsLogged.count == 2 else { return }
        XCTAssertEqual(eventsLogged.map(\.event.name), Array(repeating: MockAnalyticsEvent.completedIDCheck.name, count: 2))
        XCTAssertEqual(eventsLogged[0].parameters["key"] as? String, "value")
        // logEvent(_:) from the LoggingService extension forwards empty parameters
        XCTAssertTrue(eventsLogged[1].parameters.isEmpty)
    }
    
    func testTrackScreen() async {
        let service = MockLoggingService()
        service.trackScreen(TestScreen(), parameters: [:])
        service.finish()

        var screensVisited: [MockScreen] = []
        for await s in service.screensVisited {
            screensVisited.append(s.screen)
        }

        XCTAssertEqual(
            screensVisited,
            [
                MockScreen(name: "Welcome to GOV.UK One Login", class: "WELCOME_SCREEN")
            ]
        )
    }
}
