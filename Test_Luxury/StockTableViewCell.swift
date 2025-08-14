import UIKit
import SnapKit

class StockTableViewCell: UITableViewCell {
    static let identifier = "StockTableViewCell"
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 8
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        return imageView
    }()
    
    private let tickerLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Fonts.ticker
        label.textColor = Constants.Colors.primary
        return label
    }()
    
    private let companyNameLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Fonts.companyName
        label.textColor = Constants.Colors.secondary
        return label
    }()
    
    private let favoriteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "Fav"), for: .normal)
        button.tintColor = Constants.Colors.favorite
        button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        return button
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Fonts.price
        label.textColor = Constants.Colors.primary
        label.textAlignment = .right
        return label
    }()
    
    private let changeLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Fonts.change
        label.textAlignment = .right
        return label
    }()
    
    private var stock: Stock?
    var onFavoriteTapped: ((String) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // Фон будет устанавливаться динамически в configure
        roundCorners(radius: Constants.Layout.cornerRadius)
        selectionStyle = .none
        
        contentView.addSubview(logoImageView)
        contentView.addSubview(tickerLabel)
        contentView.addSubview(companyNameLabel)
        contentView.addSubview(favoriteButton)
        contentView.addSubview(priceLabel)
        contentView.addSubview(changeLabel)
        
        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        logoImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(40)
        }
        
        tickerLabel.snp.makeConstraints { make in
            make.leading.equalTo(logoImageView.snp.trailing).offset(12)
            make.top.equalToSuperview().offset(12)
            make.trailing.lessThanOrEqualTo(favoriteButton.snp.leading).offset(-8)
        }
        
        companyNameLabel.snp.makeConstraints { make in
            make.leading.equalTo(tickerLabel)
            make.top.equalTo(tickerLabel.snp.bottom).offset(2)
            make.trailing.lessThanOrEqualTo(favoriteButton.snp.leading).offset(-8)
        }
        
        favoriteButton.snp.makeConstraints { make in
            make.leading.equalTo(tickerLabel.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.top.equalToSuperview().offset(12)
            make.leading.greaterThanOrEqualTo(favoriteButton.snp.trailing).offset(8)
        }
        
        changeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(priceLabel)
            make.top.equalTo(priceLabel.snp.bottom).offset(2)
            make.leading.greaterThanOrEqualTo(favoriteButton.snp.trailing).offset(8)
        }
    }
    
    func configure(with stock: Stock, isAlternateRow: Bool = false) {
        self.stock = stock
        
        // Устанавливаем фон в зависимости от четности строки
        backgroundColor = isAlternateRow ? .white : Constants.Colors.cellBackground
        
        tickerLabel.text = stock.ticker
        companyNameLabel.text = stock.name
        priceLabel.text = stock.price.formatAsCurrency()
        
        let changeText = String(format: "%+.2f (%@)", stock.change, stock.changePercent.formatAsPercentage())
        changeLabel.text = changeText
        changeLabel.textColor = stock.change >= 0 ? Constants.Colors.positiveChange : Constants.Colors.negativeChange
        
        // Настройка звездочки
        if stock.isFavorite {
            // Закрашенная желтая звездочка
            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
            let filledStar = UIImage(systemName: "star.fill", withConfiguration: config)
            favoriteButton.setImage(filledStar, for: .normal)
            favoriteButton.tintColor = Constants.Colors.favorite
        } else {
            // Закрашенная серая звездочка
            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
            let filledStar = UIImage(systemName: "star.fill", withConfiguration: config)
            favoriteButton.setImage(filledStar, for: .normal)
            favoriteButton.tintColor = Constants.Colors.secondary
        }
        
        // Загрузка логотипа (здесь можно добавить кэширование)
        if let url = URL(string: stock.logo) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.logoImageView.image = image
                    }
                }
            }.resume()
        }
    }
    
    @objc private func favoriteButtonTapped() {
        guard let stock = stock else { return }
        onFavoriteTapped?(stock.ticker)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        logoImageView.image = nil
        tickerLabel.text = nil
        companyNameLabel.text = nil
        priceLabel.text = nil
        changeLabel.text = nil
    }
}
