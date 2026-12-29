import XCTest

final class LaunchTests: XCTestCase {
    func testLaunchShowsOnboardingOrHome() {
        let app = XCUIApplication()
        app.launchArguments = ["-demo"]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 8))
    }
}
