import Foundation

class StocksService {
    static let shared = StocksService()
    private let baseURL = Constants.API.baseURL
    
    private init() {}
    
    func fetchStocks(completion: @escaping (Result<[Stock], Error>) -> Void) {
        guard let url = URL(string: baseURL) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            // Проверка HTTP статуса
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 {
                    completion(.failure(NetworkError.httpError(httpResponse.statusCode)))
                    return
                }
            }
            
            do {
                let stocksArray = try JSONDecoder().decode([Stock].self, from: data)
                completion(.success(stocksArray))
            } catch {

                
                do {
                    let response = try JSONDecoder().decode(StocksResponse.self, from: data)
                    completion(.success(response.stocks))
                } catch {
    
                    

                    if let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                        
                        var stocks: [Stock] = []
                        for stockDict in json {
                            if let ticker = stockDict["symbol"] as? String,
                               let name = stockDict["name"] as? String,
                               let logo = stockDict["logo"] as? String {
                                
                                let price = (stockDict["price"] as? Double) ?? 
                                           (stockDict["price"] as? String).flatMap { Double($0) } ?? 0.0
                                
                                let change = (stockDict["change"] as? Double) ?? 
                                           (stockDict["change"] as? String).flatMap { Double($0) } ?? 0.0
                                
                                let changePercent = (stockDict["changePercent"] as? Double) ?? 
                                                  (stockDict["changePercent"] as? String).flatMap { Double($0) } ?? 0.0
                                
                                let stock = Stock(ticker: ticker, name: name, price: price, change: change, changePercent: changePercent, logo: logo)
                                stocks.append(stock)
                            }
                        }
                        
                        if !stocks.isEmpty {
                            completion(.success(stocks))
                            return
                        }
                    }
                    
                    completion(.failure(NetworkError.decodingError))
                }
            }
        }.resume()
    }
}

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case httpError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL"
        case .noData:
            return "Нет данных от сервера"
        case .decodingError:
            return "Ошибка чтения данных от сервера"
        case .httpError(let code):
            return "Ошибка сервера: \(code)"
        }
    }
}
