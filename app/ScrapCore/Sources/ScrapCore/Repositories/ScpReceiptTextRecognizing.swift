import Foundation

/// Reads the text on a photo of a receipt.
///
/// ScrapApp implements this with Apple's Vision framework. ScrapCore only knows
/// this protocol, so receipt parsing can be tested on any machine.
public protocol ScpReceiptTextRecognizing: Sendable {
    /// The pieces of text found in `imageData`, with their positions.
    /// - Throws: ``ScpError`` for every failure (REQ-D-22).
    func recognizeLines(in imageData: Data) async throws -> [ScpReceiptLine]
}
