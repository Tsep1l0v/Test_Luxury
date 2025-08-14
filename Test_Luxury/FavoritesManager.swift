import Foundation

class FavoritesManager {
    static let shared = FavoritesManager()
    private let favoritesKey = "FavoriteStocks"
    
    private init() {}
    
    var favoriteTickers: Set<String> {
        get {
            let array = UserDefaults.standard.array(forKey: favoritesKey) as? [String] ?? []
            return Set(array)
        }
        set {
            UserDefaults.standard.set(Array(newValue), forKey: favoritesKey)
        }
    }
    
    func toggleFavorite(for ticker: String) {
        var favorites = favoriteTickers
        if favorites.contains(ticker) {
            favorites.remove(ticker)
        } else {
            favorites.insert(ticker)
        }
        favoriteTickers = favorites
    }
    
    func isFavorite(_ ticker: String) -> Bool {
        return favoriteTickers.contains(ticker)
    }
    
    func getFavoriteStocks(from allStocks: [Stock]) -> [Stock] {
        return allStocks.filter { isFavorite($0.ticker) }
    }
}
