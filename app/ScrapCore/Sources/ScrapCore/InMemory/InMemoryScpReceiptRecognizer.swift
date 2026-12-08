import Foundation

/// A recognizer that ignores the photo and returns a made-up grocery receipt.
/// Used in previews and tests, and handy in the Simulator, which has no camera.
public struct InMemoryScpReceiptRecognizer: ScpReceiptTextRecognizing {
    private let lines: [ScpReceiptLine]

    /// Creates a recognizer that returns `lines`, or a sample receipt by default.
    public init(lines: [ScpReceiptLine] = InMemoryScpReceiptRecognizer.sampleReceipt) {
        self.lines = lines
    }

    public func recognizeLines(in imageData: Data) async throws -> [ScpReceiptLine] {
        lines
    }

    /// A short receipt: names on the left, prices on the right.
    public static let sampleReceipt: [ScpReceiptLine] = {
        let rows: [(String, String)] = [
            ("ORG BNLS CHKN BRST", "8.99"),
            ("GRN ONION", "0.99"),
            ("2 X BANANAS", "1.98"),
            ("0004011 MILK 2% GAL", "3.49 F"),
            ("SUBTOTAL", "15.45"),
            ("TAX", "0.00"),
            ("TOTAL", "15.45"),
            ("VISA", "15.45"),
        ]
        return rows.enumerated().flatMap { index, row -> [ScpReceiptLine] in
            let y = 0.10 + Double(index) * 0.05
            return [
                ScpReceiptLine(text: row.0, x: 0.05, y: y),
                ScpReceiptLine(text: row.1, x: 0.80, y: y + 0.002),
            ]
        }
    }()
}
