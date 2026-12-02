import XCTest
@testable import FlatKit

final class TokensTests: XCTestCase {
    func testSpacingScale() {
        let scale: [CGFloat] = [
            Spacing.x1, Spacing.x2, Spacing.x3, Spacing.x4, Spacing.x5,
            Spacing.x6, Spacing.x8, Spacing.x10, Spacing.x12
        ]
        XCTAssertEqual(scale, [4, 8, 12, 16, 20, 24, 32, 40, 48])
    }

    func testRadiusScale() {
        XCTAssertEqual([Radius.sm, Radius.md, Radius.lg, Radius.xl], [8, 12, 16, 24])
    }

    func testTouchTargetMatchesPlatform() {
        #if os(macOS)
        XCTAssertEqual(TouchTarget.hitRegion, 28)
        XCTAssertEqual(TouchTarget.minimumVisual, 20)
        #else
        XCTAssertEqual(TouchTarget.hitRegion, 44)
        XCTAssertEqual(TouchTarget.minimumVisual, 28)
        #endif
    }
}
