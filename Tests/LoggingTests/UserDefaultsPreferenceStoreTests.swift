@testable import Logging
import XCTest

final class UserDefaultsPreferenceStoreTests: XCTestCase {
    
    private var sut: UserDefaultsPreferenceStore!
    private var defaults: UserDefaults!
    
    override func setUp() {
        super.setUp()
        defaults = UserDefaults()
        sut = UserDefaultsPreferenceStore(defaults: defaults)
    }
    
    override func tearDown() {
        super.tearDown()
        
        defaults.removeObject(forKey: "hasAskedForAnalyticsPermissions")
        defaults.removeObject(forKey: "hasAcceptedAnalytics")
        defaults = nil
    }
}

// MARK: - Preference change
extension UserDefaultsPreferenceStoreTests {
    func testFetchValue() {
        XCTAssertNil(
            sut.hasAcceptedAnalytics
        )
        
        defaults.set(true, forKey: "hasAskedForAnalyticsPermissions")
        defaults.set(true, forKey: "hasAcceptedAnalytics")
        
        XCTAssertEqual(sut.hasAcceptedAnalytics, true)
        
        defaults.set(false, forKey: "hasAcceptedAnalytics")
        XCTAssertEqual(sut.hasAcceptedAnalytics, false)
    }
    
    func testClearAnalyticsPreference() {
        sut.hasAcceptedAnalytics = nil
        
        XCTAssertFalse(defaults.bool(forKey: "hasAskedForAnalyticsPermissions"))
        XCTAssertFalse(defaults.bool(forKey: "hasAcceptedAnalytics"))
    }
    
    func testAcceptAnalytics() {
        sut.hasAcceptedAnalytics = true
        
        XCTAssertTrue(defaults.bool(forKey: "hasAskedForAnalyticsPermissions"))
        XCTAssertTrue(defaults.bool(forKey: "hasAcceptedAnalytics"))
    }
    
    func testDenyAnalytics() {
        sut.hasAcceptedAnalytics = false
        
        XCTAssertTrue(defaults.bool(forKey: "hasAskedForAnalyticsPermissions"))
        XCTAssertFalse(defaults.bool(forKey: "hasAcceptedAnalytics"))
    }
}

// MARK: - Subscribe to stream
extension UserDefaultsPreferenceStoreTests {
    func testSubscribeToExternalUpdates() async {
        let s = sut.stream()

        defaults.set(true, forKey: "hasAskedForAnalyticsPermissions")
        defaults.set(true, forKey: "hasAcceptedAnalytics")

        let posted: [Bool] = await s.prefix(2).reduce(into: []) { array, value in array.append(value )}

        XCTAssertEqual(posted, [true, true])
    }
}
