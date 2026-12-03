import Foundation

/// Common receipt abbreviations and their full words. Grow this table as you
/// scan real receipts: every wrong name you fix by hand is a new row.
public enum ScpReceiptAbbreviations {
    public static let table: [String: String] = [
        "org": "organic", "orgnc": "organic",
        "chkn": "chicken", "chk": "chicken", "chic": "chicken",
        "brst": "breast", "bnls": "boneless", "sknls": "skinless",
        "grn": "green", "blk": "black", "wht": "white", "whl": "whole",
        "mlk": "milk", "bttr": "butter", "btr": "butter",
        "chs": "cheese", "chse": "cheese", "chz": "cheese",
        "shrd": "shredded", "crm": "cream", "yog": "yogurt", "yogrt": "yogurt",
        "tom": "tomato", "tomat": "tomato", "toms": "tomatoes",
        "pep": "pepper", "pprs": "peppers",
        "grnd": "ground", "bf": "beef", "brd": "bread",
        "veg": "vegetable", "vegs": "vegetables",
        "frz": "frozen", "fzn": "frozen", "swt": "sweet",
        "mozz": "mozzarella", "parm": "parmesan", "ched": "cheddar",
        "cuc": "cucumber", "avo": "avocado",
        "bnna": "banana", "bana": "banana", "bnnas": "bananas",
        "strwbry": "strawberry", "blubry": "blueberry",
        "orng": "orange", "lmn": "lemon", "ptato": "potato",
    ]

    /// Size and flag words that are not part of the ingredient's name.
    static let noise: Set<String> = [
        "lb", "lbs", "oz", "ct", "pk", "pkg", "ea", "each", "kg", "gal", "ml",
    ]
}
