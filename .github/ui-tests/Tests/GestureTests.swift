import XCTest

final class GestureTests: AppTestCase {
    private var card: XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'iOS Developer' OR label CONTAINS 'Mobile Engineer'")).firstMatch
    }

    override func setUp() async throws {
        try await super.setUp()
        open(expecting: "Ready — Halil")
    }

    func testTapsAndSwipes() throws {
        card.tap()
        expect("Single tap — Ibrahim")
        card.doubleTap()
        expect("Double tap — card reset")
        card.swipeLeft(velocity: .fast)
        expect("Swipe left — Halil")
        card.swipeRight(velocity: .fast)
        expect("Swipe right — Ibrahim")
        card.press(forDuration: 1)
        expect("Long press — card reset")
    }

    func testTheCardFollowsTheFingers() throws {
        try screenshot("card")
        let start = card.frame
        let center = card.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        center.press(
            forDuration: 0.05, thenDragTo: center.withOffset(CGVector(dx: 40, dy: 70)), withVelocity: 120,
            thenHoldForDuration: 0.5
        )
        expect("Pan ended")
        XCTAssertGreaterThan(card.frame.midY, start.midY + 30)
        let log = try XCTUnwrap(app.textViews.firstMatch.value as? String)
        XCTAssertTrue(log.contains("Pan → ended"), log)
        card.rotate(0.35, withVelocity: 1)
        expect("Rotation")
        try screenshot("moved")
        tap("Reset card")
        expect("Reset button — card reset")
        card.pinch(withScale: 1.4, velocity: 1)
        expect("Pinch — scale")
        XCTAssertGreaterThan(card.frame.width, start.width)
    }

    func testSettingsTurnARecognizerOff() throws {
        tap("Gesture settings")
        expect("Single tap")
        try screenshot("settings")
        app.switches.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        card.tap()
        sleep(1)
        expect("Ready — Halil")
        tap("Gesture settings")
        tap("Reset")
        app.navigationBars.buttons.firstMatch.tap()
        card.tap()
        expect("Single tap — Ibrahim")
    }

    func testTheMenuOfTheLog() throws {
        card.tap()
        expect("Single tap — Ibrahim")
        let log = app.textViews.firstMatch
        for _ in 1...3 where !log.isHittable { app.swipeUp() }
        log.press(forDuration: 1)
        tap("Clear gesture log")
        expect("Gesture log")
    }
}
