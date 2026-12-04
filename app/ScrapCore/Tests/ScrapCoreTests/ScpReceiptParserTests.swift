import XCTest

@testable import ScrapCore

final class ScpReceiptParserTests: XCTestCase {
    private let parser = ScpReceiptParser()

    /// Builds a receipt where each row is a name on the left and a price on the right.
    private func receipt(_ rows: [(String, String)]) -> [ScpReceiptLine] {
        rows.enumerated().flatMap { index, row -> [ScpReceiptLine] in
            let y = 0.10 + Double(index) * 0.05
            return [
                ScpReceiptLine(text: row.0, x: 0.05, y: y),
                ScpReceiptLine(text: row.1, x: 0.80, y: y + 0.003),
            ]
        }
    }

    func test_parse_joinsNameAndPriceOnTheSameRow() {
        let items = parser.parse(receipt([("GRN ONION", "0.99")]))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "green onion")
        XCTAssertEqual(items[0].price, Decimal(string: "0.99"))
    }

    func test_parse_expandsAbbreviations() {
        let items = parser.parse(receipt([("ORG BNLS CHKN BRST", "8.99")]))
        XCTAssertEqual(items.first?.name, "organic boneless chicken breast")
    }

    func test_parse_skipsTotalsTaxAndPaymentRows() {
        let items = parser.parse(receipt([
            ("MILK", "3.49"), ("SUBTOTAL", "3.49"), ("TAX", "0.00"), ("TOTAL", "3.49"), ("VISA", "3.49"),
        ]))
        XCTAssertEqual(items.map(\.name), ["milk"])
    }

    func test_parse_removesStoreCodeSizeAndTaxFlag() {
        let items = parser.parse(receipt([("0004011 MILK 2% GAL", "3.49 F")]))
        XCTAssertEqual(items.first?.name, "milk")
        XCTAssertEqual(items.first?.price, Decimal(string: "3.49"))
    }

    func test_parse_readsLeadingQuantity() {
        let items = parser.parse(receipt([("2 X BANANAS", "1.98")]))
        XCTAssertEqual(items.first?.quantity, 2)
        XCTAssertEqual(items.first?.name, "bananas")
    }

    func test_parse_skipsDiscountsAndRowsWithoutAPrice() {
        let items = parser.parse(receipt([("EGGS", "2.99"), ("STORE SPECIAL", "1.00-"), ("THANKS FOR SHOPPING", "")]))
        XCTAssertEqual(items.map(\.name), ["eggs"])
    }

    func test_parse_skipsPerUnitContinuationRows() {
        let items = parser.parse(receipt([("2 @ 1.49", "2.98")]))
        XCTAssertTrue(items.isEmpty)
    }

    func test_parse_returnsItemsTopToBottom() {
        let lines = [
            ScpReceiptLine(text: "RICE", x: 0.05, y: 0.30), ScpReceiptLine(text: "4.00", x: 0.8, y: 0.30),
            ScpReceiptLine(text: "EGGS", x: 0.05, y: 0.20), ScpReceiptLine(text: "2.99", x: 0.8, y: 0.20),
        ]
        XCTAssertEqual(parser.parse(lines).map(\.name), ["eggs", "rice"])
    }

    func test_parse_whenNothingIsReadable_returnsEmpty() {
        XCTAssertTrue(parser.parse([]).isEmpty)
    }

    func test_sampleReceipt_producesFourItems() {
        let items = parser.parse(InMemoryScpReceiptRecognizer.sampleReceipt)
        XCTAssertEqual(items.map(\.name), ["organic boneless chicken breast", "green onion", "bananas", "milk"])
    }
}
