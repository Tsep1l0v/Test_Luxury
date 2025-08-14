import Foundation

struct Stock: Codable {
    let ticker: String
    let name: String
    let price: Double
    let change: Double
    let changePercent: Double
    let logo: String
    
    var isFavorite: Bool = false
    
    init(ticker: String, name: String, price: Double, change: Double, changePercent: Double, logo: String) {
        self.ticker = ticker
        self.name = name
        self.price = price
        self.change = change
        self.changePercent = changePercent
        self.logo = logo
    }
    
    enum CodingKeys: String, CodingKey {
        case ticker = "symbol"
        case name
        case price
        case change
        case changePercent = "changePercent"
        case logo
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        ticker = try container.decode(String.self, forKey: .ticker)
        name = try container.decode(String.self, forKey: .name)
        
        if let priceDouble = try? container.decode(Double.self, forKey: .price) {
            price = priceDouble
        } else if let priceString = try? container.decode(String.self, forKey: .price),
                  let priceDouble = Double(priceString) {
            price = priceDouble
        } else {
            price = 0.0
        }
        
        if let changeDouble = try? container.decode(Double.self, forKey: .change) {
            change = changeDouble
        } else if let changeString = try? container.decode(String.self, forKey: .change),
                  let changeDouble = Double(changeString) {
            change = changeDouble
        } else {
            change = 0.0
        }
        
        if let percentDouble = try? container.decode(Double.self, forKey: .changePercent) {
            changePercent = percentDouble
        } else if let percentString = try? container.decode(String.self, forKey: .changePercent),
                  let percentDouble = Double(percentString) {
            changePercent = percentDouble
        } else {
            changePercent = 0.0
        }
        
        logo = try container.decode(String.self, forKey: .logo)
    }
}

struct StocksResponse: Codable {
    let stocks: [Stock]
}
