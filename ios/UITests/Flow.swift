import XCTest

final class Flow: XCTestCase {
    @MainActor func testLiveFeed() {
        let app = XCUIApplication()
        app.launch()
        let row = app.collectionViews.buttons.matching(identifier: "eventRow").firstMatch
        guard row.waitForExistence(timeout: 90) else {
            return XCTFail("No live USGS events appeared")
        }
        let title = row.label
        row.tap()
        let place = app.staticTexts["detailPlace"]
        XCTAssertTrue(place.waitForExistence(timeout: 10))
        XCTAssertFalse(place.label.isEmpty)
        XCTAssertTrue(title.contains(place.label))
        app.buttons["closeDetail"].tap()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
    }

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
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@ OR value == %@", "12.0 km", "12.0 km")).firstMatch.exists)
        app.buttons["closeDetail"].tap()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
    }
}
