import XCTest
import UIKit
@testable import EdgeToEdgePlugin

class EdgeToEdgeTests: XCTestCase {
    func testParseHexColorSupportsRgbAndArgb() {
        let rgb = EdgeToEdge.parseHexColor("#0F172A")
        XCTAssertNotNil(rgb)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        rgb?.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertEqual(red, 15.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(green, 23.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(blue, 42.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(alpha, 1.0, accuracy: 0.001)

        let argb = EdgeToEdge.parseHexColor("#80FFFFFF")
        XCTAssertNotNil(argb)
        argb?.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertEqual(alpha, 128.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(red, 1.0, accuracy: 0.001)
    }

    func testParseHexColorRejectsInvalidInput() {
        XCTAssertNil(EdgeToEdge.parseHexColor("0F172A"))
        XCTAssertNil(EdgeToEdge.parseHexColor("#FFF"))
        XCTAssertNil(EdgeToEdge.parseHexColor("#ZZZZZZ"))
    }

    func testValidateBarStyle() {
        XCTAssertEqual(EdgeToEdge.validateBarStyle("light"), "light")
        XCTAssertEqual(EdgeToEdge.validateBarStyle("dark"), "dark")
        XCTAssertNil(EdgeToEdge.validateBarStyle("default"))
    }

    func testSafeAreaInsetsDataFromEdgeInsets() {
        let insets = SafeAreaInsetsData(edgeInsets: UIEdgeInsets(top: 59, left: 0, bottom: 34, right: 0))
        XCTAssertEqual(insets.top, 59)
        XCTAssertEqual(insets.bottom, 34)
        XCTAssertEqual(insets.left, 0)
        XCTAssertEqual(insets.right, 0)
        XCTAssertEqual(insets.toDictionary()["top"], 59)
    }
}
