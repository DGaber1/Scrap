import Foundation

/// One purchased item found on a receipt, before the user confirms it.
public struct ScpReceiptItem: Identifiable, Equatable, Sendable {
    public let id: UUID
    /// The row exactly as it was read, kept so the user can see where the name came from.
    public let rawText: String
    /// A cleaned-up name such as "organic boneless chicken breast".
    public var name: String
    /// What was paid for this line, when a price was found.
    public var price: Decimal?
    public var quantity: Int

    /// Creates a receipt item.
    public init(
        id: UUID = UUID(),
        rawText: String,
        name: String,
        price: Decimal? = nil,
        quantity: Int = 1
    ) {
        self.id = id
        self.rawText = rawText
        self.name = name
        self.price = price
        self.quantity = quantity
    }
}
