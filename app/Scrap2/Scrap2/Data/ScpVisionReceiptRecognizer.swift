import Foundation
import ScrapCore
import UIKit
import Vision

/// Reads receipt text on the device with Apple's Vision framework. Free, offline,
/// and the photo never leaves the phone.
struct ScpVisionReceiptRecognizer: ScpReceiptTextRecognizing {

    func recognizeLines(in imageData: Data) async throws -> [ScpReceiptLine] {
        guard let image = UIImage(data: imageData), let cgImage = Self.upright(image) else {
            throw ScpError.invalidInput
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Correction turns receipt abbreviations such as "CHKN" into unrelated real words.
        request.usesLanguageCorrection = false
        request.recognitionLanguages = ["en-US"]

        do {
            try VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        } catch {
            throw ScpError.unknown(String(describing: error))
        }

        return (request.results ?? []).compactMap { observation in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            let box = observation.boundingBox
            return ScpReceiptLine(
                text: candidate.string,
                x: Double(box.minX),
                // Vision measures from the bottom of the photo; the parser expects the top.
                y: Double(1 - box.midY),
                confidence: Double(candidate.confidence)
            )
        }
    }

    /// Redraws the photo so its pixels are upright. Photos from the camera carry a rotation
    /// flag that `cgImage` ignores, which would send Vision a sideways receipt.
    private static func upright(_ image: UIImage) -> CGImage? {
        guard image.imageOrientation != .up else { return image.cgImage }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: image.size)) }.cgImage
    }
}
