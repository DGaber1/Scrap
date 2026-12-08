import Foundation

/// One piece of text found on a receipt photo, with where it sat on the page.
///
/// The recognizer in ScrapApp turns Vision's results into these, so everything
/// that reads receipts in ScrapCore stays free of Vision and UIKit.
public struct ScpReceiptLine: Equatable, Sendable {
    public let text: String
    /// The left edge, from 0 (left of the photo) to 1 (right of the photo).
    public let x: Double
    /// The vertical center, from 0 (top of the photo) to 1 (bottom of the photo).
    public let y: Double
    /// How sure the recognizer is, from 0 to 1.
    public let confidence: Double

    /// Creates a recognized line.
    public init(text: String, x: Double, y: Double, confidence: Double = 1) {
        self.text = text
        self.x = x
        self.y = y
        self.confidence = confidence
    }
}
