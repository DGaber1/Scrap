import Foundation
import Observation
import ScrapCore

/// Scans a receipt, lets the user fix what was read, then adds the items to the kitchen.
@MainActor
@Observable
final class ScpReceiptUploadViewModel {

    /// One row on the review screen.
    struct ReviewItem: Identifiable, Equatable {
        let id: UUID
        var name: String
        var price: Decimal?
        var quantity: Int
        var isIncluded = true
    }

    /// `.loaded` holds how many items were found.
    private(set) var state: ScpViewState<Int> = .idle
    /// Editable, so the review screen can bind to it.
    var reviewItems: [ReviewItem] = []

    private let recognizer: any ScpReceiptTextRecognizing
    private let ingredientRepository: any ScpIngredientRepository
    private let parser = ScpReceiptParser()

    init(recognizer: any ScpReceiptTextRecognizing, ingredientRepository: any ScpIngredientRepository) {
        self.recognizer = recognizer
        self.ingredientRepository = ingredientRepository
    }

    var includedCount: Int { reviewItems.filter { $0.isIncluded && !trimmed($0.name).isEmpty }.count }

    /// Reads each page, parses it into items, and moves to the review step.
    func scan(pages: [Data]) async {
        guard !pages.isEmpty else { return }
        state = .loading
        do {
            var items: [ScpReceiptItem] = []
            // Each page is parsed on its own because row positions restart at the top of every page.
            for page in pages {
                let lines = try await recognizer.recognizeLines(in: page)
                items += parser.parse(lines)
            }
            reviewItems = items.map {
                ReviewItem(id: $0.id, name: $0.name.capitalized, price: $0.price, quantity: $0.quantity)
            }
            state = reviewItems.isEmpty ? .empty : .loaded(reviewItems.count)
        } catch {
            state = .failed((error as? ScpError) ?? .unknown(String(describing: error)))
        }
    }

    /// Adds every ticked item to the fridge and returns how many were added.
    /// Items are matched to a known ingredient when Spoonacular finds one; otherwise the typed name is used.
    @discardableResult
    func addIncludedItems(to kitchen: ScpKitchenViewModel) async -> Int {
        var added = 0
        for item in reviewItems where item.isIncluded {
            let name = trimmed(item.name)
            guard !name.isEmpty else { continue }
            let match = try? await ingredientRepository.searchIngredients(matching: name.lowercased())
            await kitchen.addIngredient(match?.first ?? ScpIngredient(name: name), to: .fridge)
            added += 1
        }
        return added
    }

    func reset() {
        reviewItems = []
        state = .idle
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
