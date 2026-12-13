import XCTest

final class Flow: XCTestCase {
    @MainActor func testBrowse() {
        let app = XCUIApplication()
        app.launchArguments = ["--fixture"]
        app.launch()
        let row = app.buttons["eventRow"]
        XCTAssertTrue(row.waitForExistence(timeout: 20))
        row.tap()
        let place = app.staticTexts["detailPlace"]
        XCTAssertTrue(place.waitForExistence(timeout: 10))
        XCTAssertEqual(place.label, "Test Coast")
        XCTAssertTrue(app.staticTexts["12.0 km"].exists)
        app.buttons["closeDetail"].tap()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
    }
}
