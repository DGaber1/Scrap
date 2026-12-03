import Foundation

/// Turns the text Vision found on a receipt into a list of purchased items.
///
/// Receipts print an item's name on the left and its price on the right, and
/// Vision usually returns those as separate pieces of text. The parser first
/// groups pieces that sit at the same height into one row, then keeps the rows
/// that end in a price and drops totals, tax, and payment lines.
public struct ScpReceiptParser: Sendable {
    /// How far apart (as a share of the photo's height) two pieces of text can
    /// sit and still count as the same row.
    public var rowTolerance: Double

    /// Creates a parser.
    public init(rowTolerance: Double = 0.012) {
        self.rowTolerance = rowTolerance
    }

    /// The items found in `lines`, top to bottom. Rows that are not items are skipped.
    public func parse(_ lines: [ScpReceiptLine]) -> [ScpReceiptItem] {
        rows(from: lines).compactMap(item(fromRow:))
    }

    // MARK: - Rows

    /// Joins text that sits at the same height into one string per row, left to right.
    func rows(from lines: [ScpReceiptLine]) -> [String] {
        let sorted = lines.sorted { $0.y < $1.y }
        var groups: [[ScpReceiptLine]] = []
        for line in sorted {
            if let anchor = groups.last?.first, abs(line.y - anchor.y) <= rowTolerance {
                groups[groups.count - 1].append(line)
            } else {
                groups.append([line])
            }
        }
        return groups.map { group in
            group.sorted { $0.x < $1.x }.map(\.text).joined(separator: " ")
        }
    }

    // MARK: - Items

    /// Words that mark a row as something other than a purchased item.
    private static let skipPhrases = [
        "subtotal", "sub total", "total", "tax", "change", "balance", "cash",
        "credit", "debit", "visa", "mastercard", "amex", "discover", "card",
        "approved", "auth", "thank", "savings", "you saved", "coupon", "points",
        "reward", "member", "items sold", "item count", "tender", "payment",
        "receipt", "survey", "refund", "amount due", "www.",
    ]

    /// Name, then a price such as 3.49 or $3.49, then an optional tax flag such as F or T.
    /// A trailing "-" means a discount.
    private static let priceAtEnd = try! NSRegularExpression(
        pattern: #"^(.*?)\s*\$?\s*(\d{1,4})[.,](\d{2})\s*(-|[A-Za-z]{1,2})?\s*$"#
    )

    private func item(fromRow row: String) -> ScpReceiptItem? {
        let trimmed = row.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowered = trimmed.lowercased()
        guard !trimmed.isEmpty else { return nil }
        guard !Self.skipPhrases.contains(where: { lowered.contains($0) }) else { return nil }

        let text = trimmed as NSString
        let whole = NSRange(location: 0, length: text.length)
        guard let match = Self.priceAtEnd.firstMatch(in: trimmed, range: whole) else { return nil }

        let flagRange = match.range(at: 4)
        if flagRange.location != NSNotFound, text.substring(with: flagRange) == "-" { return nil }

        let namePart = text.substring(with: match.range(at: 1))
        let dollars = text.substring(with: match.range(at: 2))
        let cents = text.substring(with: match.range(at: 3))
        guard let (name, quantity) = cleaned(namePart) else { return nil }

        return ScpReceiptItem(
            rawText: trimmed,
            name: name,
            price: Decimal(string: "\(dollars).\(cents)"),
            quantity: quantity
        )
    }

    /// Strips store codes, sizes, and symbols, expands abbreviations, and finds a leading
    /// quantity such as "2 X". Returns `nil` when nothing that looks like a name is left.
    private func cleaned(_ raw: String) -> (String, Int)? {
        var text = raw.lowercased()
        var quantity = 1

        // A long number at the start is the store's product code.
        text = text.replacingOccurrences(of: #"^\s*\d{4,}\s*"#, with: "", options: .regularExpression)

        // "2 x bananas", "2x bananas"
        if let range = text.range(of: #"^\s*\d{1,2}\s*[x@]\s+"#, options: .regularExpression) {
            quantity = Int(text[range].filter(\.isNumber)) ?? 1
            text.removeSubrange(range)
        }

        // Sizes such as 1.5lb, 16 oz, 12ct.
        text = text.replacingOccurrences(
            of: #"\b\d+(\.\d+)?\s*(lbs?|oz|ct|pk|kg|g|gal|l|ml)\b"#,
            with: " ",
            options: .regularExpression
        )

        // Keep only letters and spaces.
        let lettersOnly = String(text.map { $0.isLetter || $0 == " " ? $0 : " " })

        let words = lettersOnly
            .split(separator: " ")
            .map(String.init)
            .filter { $0.count > 1 && !ScpReceiptAbbreviations.noise.contains($0) }
            .map { ScpReceiptAbbreviations.table[$0] ?? $0 }

        let name = words.joined(separator: " ")
        guard name.filter(\.isLetter).count >= 3 else { return nil }
        return (name, quantity)
    }
}
