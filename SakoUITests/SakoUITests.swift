import XCTest

final class SakoUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testTabBarNavigatesBetweenSections() throws {
        let app = XCUIApplication()
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 10))

        for tab in ["Rekapan", "Penjualan", "Produk"] {
            XCTAssertTrue(tabBar.buttons[tab].exists, "Missing \(tab) tab")
        }

        tabBar.buttons["Produk"].tap()
        XCTAssertTrue(app.staticTexts["Kelola Produk"].waitForExistence(timeout: 5))

        tabBar.buttons["Penjualan"].tap()
        XCTAssertTrue(app.staticTexts["Kelola Penjualan"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testAddProductFormShowsFields() throws {
        let app = XCUIApplication()
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 10))
        tabBar.buttons["Produk"].tap()

        app.buttons["Tambah"].tap()

        XCTAssertTrue(app.staticTexts["Tambah Produk"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Nama Produk"].exists)
        XCTAssertTrue(app.staticTexts["Harga"].exists)
        XCTAssertTrue(app.textFields["Contoh: Nasi Goreng"].exists)
        XCTAssertTrue(app.textFields["15.000"].exists)
    }
}
