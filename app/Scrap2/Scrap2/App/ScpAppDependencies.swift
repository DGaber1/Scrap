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

    /// Uses Spoonacular when `Secrets.plist` holds a key, and real Supabase accounts when it holds
    /// a Supabase URL and key; otherwise sample data and preview accounts, so the app always runs.
    static func makeDefault() -> ScpAppDependencies {
        let secrets = ScpSecretsLoader.load()
        let authService = makeAuthService(config: secrets)
        guard let config = secrets, config.hasSpoonacularKey else {
            return makeSample(kitchen: ScpKitchen(), authService: authService)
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
            authService: authService,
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

    /// Real Supabase accounts when `Secrets.plist` has a Supabase URL and key; preview accounts otherwise.
    private static func makeAuthService(config: ScpConfig?) -> any ScpAuthService {
        guard let credentials = config?.supabaseCredentials else { return InMemoryScpAuthService() }
        return ScpSupabaseAuthService(url: credentials.url, key: credentials.key)
    }

    private static func makeSample(
        kitchen: ScpKitchen,
        receiptRecognizer: any ScpReceiptTextRecognizing = ScpVisionReceiptRecognizer(),
        authService: any ScpAuthService = InMemoryScpAuthService()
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
            authService: authService,
            reminderScheduler: ScpNoReminderScheduler(),
            substitutionFinder: ScpSubstitutionFinder(),
            recipeMatcher: ScpRecipeMatcher(),
            groceryListBuilder: ScpGroceryListBuilder(),
            receiptRecognizer: receiptRecognizer,
            usesLiveRecipes: false
        )
    }
}
