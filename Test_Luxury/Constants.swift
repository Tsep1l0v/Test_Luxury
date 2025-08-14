import UIKit

struct Constants {
    struct Colors {
        static let primary = UIColor.black
        static let secondary = UIColor.systemGray
        static let background = UIColor.white
        static let cellBackground = UIColor.systemGray6
        static let positiveChange = UIColor.systemGreen
        static let negativeChange = UIColor.systemRed
        static let favorite = UIColor.systemYellow
    }
    
    struct Fonts {
        static let title = UIFont(name: "Montserrat-Bold", size: 24) ?? .boldSystemFont(ofSize: 24)
        static let subtitle = UIFont(name: "Montserrat-Regular", size: 24) ?? .systemFont(ofSize: 24)
        static let header = UIFont(name: "Montserrat-Bold", size: 18) ?? .boldSystemFont(ofSize: 18)
        static let ticker = UIFont(name: "Montserrat-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        static let price = UIFont(name: "Montserrat-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        static let companyName = UIFont(name: "Montserrat-Regular", size: 14) ?? .systemFont(ofSize: 14)
        static let change = UIFont(name: "Montserrat-Regular", size: 14) ?? .systemFont(ofSize: 14)
        static let button = UIFont(name: "Montserrat-Regular", size: 14) ?? .systemFont(ofSize: 14)
        static let search = UIFont(name: "Montserrat-Regular", size: 16) ?? .systemFont(ofSize: 16)
    }
    
    struct Layout {
        static let cornerRadius: CGFloat = 12
        static let buttonCornerRadius: CGFloat = 16
        static let searchCornerRadius: CGFloat = 22
        static let logoSize: CGFloat = 40
        static let cellHeight: CGFloat = 80
        static let spacing: CGFloat = 16
        static let smallSpacing: CGFloat = 8
        static let mediumSpacing: CGFloat = 12
        static let largeSpacing: CGFloat = 32
    }
    
    struct API {
        static let baseURL = "https://mustdev.ru/api/stocks.json"
    }
}
