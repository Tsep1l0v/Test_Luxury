import UIKit

extension UIView {
    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }
    
    func roundCorners(radius: CGFloat) {
        layer.cornerRadius = radius
        clipsToBounds = true
    }
}

extension String {
    func localizedCaseInsensitiveContains(_ string: String) -> Bool {
        return self.range(of: string, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}

extension Double {
    func formatAsCurrency() -> String {
        return String(format: "$%.2f", self)
    }
    
    func formatAsPercentage() -> String {
        return String(format: "%.2f%%", self)
    }
}


