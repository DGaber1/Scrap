import Foundation
import ScrapCore

/// The one place that creates concrete repositories and clients (REQ-D-06).
/// Everything else receives them through its initializer.
struct ScpAppDependencies {
    let recipeRepository: any ScpRecipeRepository
    let ingredientRepository: any ScpIngredientRepository
    let kitchenRepository: any ScpKitchenRepository
    let groceryListRepository: any ScpGroceryListRepository
    let favoritesRepository: any ScpFavoritesRepository
    let communityRepository: any ScpCommunityRepository
    let feedRepository: any ScpFeedRepository
    let friendsRepository: any ScpFriendsRepository
    let authService: any ScpAuthService
    let reminderScheduler: any ScpReminderScheduling
    let substitutionFinder: ScpSubstitutionFinder
    let recipeMatcher: ScpRecipeMatcher
    let groceryListBuilder: ScpGroceryListBuilder
    let receiptRecognizer: any ScpReceiptTextRecognizing
    /// True when recipes come from the real Spoonacular API instead of sample data.
    let usesLiveRecipes: Bool

    /// Uses Spoonacular when `Secrets.plist` holds a key; otherwise sample data,
    /// so the app always runs.
    static func makeDefault() -> ScpAppDependencies {
        guard let config = ScpSecretsLoader.load(), config.hasSpoonacularKey else {
            return makeSample(kitchen: ScpKitchen())
        }
        let client = ScpSpoonacularRecipeClient(config: config)
        return ScpAppDependencies(
            recipeRepository: ScpSpoonacularRecipeRepository(client: client),
            ingredientRepository: ScpSpoonacularIngredientRepository(client: client),
            kitchenRepository: ScpUserDefaultsKitchenRepository(),
            groceryListRepository: ScpUserDefaultsGroceryListRepository(),
            favoritesRepository: ScpUserDefaultsFavoritesRepository(),
            communityRepository: InMemoryScpCommunityRepository(),
            feedRepository: InMemoryScpFeedRepository(),
            friendsRepository: InMemoryScpFriendsRepository(),
            authService: InMemoryScpAuthService(),
            reminderScheduler: ScpLocalNotificationScheduler(),
            substitutionFinder: ScpSubstitutionFinder(),
            recipeMatcher: ScpRecipeMatcher(),
            groceryListBuilder: ScpGroceryListBuilder(),
            receiptRecognizer: ScpVisionReceiptRecognizer(),
            usesLiveRecipes: true
        )
    }

    /// Sample data, for previews.
    static func preview() -> ScpAppDependencies {
        makeSample(kitchen: ScpSampleData.kitchen, receiptRecognizer: InMemoryScpReceiptRecognizer())
    }

    private static func makeSample(
        kitchen: ScpKitchen,
        receiptRecognizer: any ScpReceiptTextRecognizing = ScpVisionReceiptRecognizer()
    ) -> ScpAppDependencies {
        ScpAppDependencies(
            recipeRepository: InMemoryScpRecipeRepository(),
            ingredientRepository: InMemoryScpIngredientRepository(),
            kitchenRepository: InMemoryScpKitchenRepository(kitchen: kitchen),
            groceryListRepository: InMemoryScpGroceryListRepository(),
            favoritesRepository: InMemoryScpFavoritesRepository(),
            communityRepository: InMemoryScpCommunityRepository(),
            feedRepository: InMemoryScpFeedRepository(),
            friendsRepository: InMemoryScpFriendsRepository(),
            authService: InMemoryScpAuthService(),
            reminderScheduler: ScpNoReminderScheduler(),
            substitutionFinder: ScpSubstitutionFinder(),
            recipeMatcher: ScpRecipeMatcher(),
            groceryListBuilder: ScpGroceryListBuilder(),
            receiptRecognizer: receiptRecognizer,
            usesLiveRecipes: false
        )
    }
}
