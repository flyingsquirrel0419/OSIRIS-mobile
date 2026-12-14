import XCTest

final class Flow: XCTestCase {
    @MainActor func testDashboard() {
        let app = XCUIApplication()
        app.launchArguments = ["-earthquakesOnly", "NO"]
        app.launch()
        let layers = app.webViews.switches["LAYERS"].firstMatch
        guard layers.waitForExistence(timeout: 90) else {
            return XCTFail("OSIRIS mobile navigation did not load")
        }
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: layers)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 30), .completed)
        let home = XCTAttachment(screenshot: app.screenshot())
        home.lifetime = .keepAlways
        add(home)
        layers.tap()
        let panelTitle = app.webViews.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS[c] %@", "LAYERS & STATS")
        ).firstMatch
        XCTAssertTrue(panelTitle.waitForExistence(timeout: 30))
        let panel = XCTAttachment(screenshot: app.screenshot())
        panel.lifetime = .keepAlways
        add(panel)
    }

    @MainActor func testLiveFeed() {
        let app = XCUIApplication()
        app.launchArguments = ["-earthquakesOnly", "YES"]
        app.launch()
        let row = app.buttons.matching(identifier: "eventRow").firstMatch
        guard row.waitForExistence(timeout: 30) else {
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
        app.launchArguments = ["-earthquakesOnly", "YES", "--fixture"]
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
