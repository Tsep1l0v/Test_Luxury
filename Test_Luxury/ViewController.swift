//
//  ViewController.swift
//  Test_Luxury
//
//  Created by Дмитрий Цепилов on 14.08.2025.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    
    private var allStocks: [Stock] = []
    private var filteredStocks: [Stock] = []
    private var isShowingFavorites = false
    private var searchText = ""
    
    private let searchTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Find company or ticker"
        textField.font = Constants.Fonts.search
        textField.textColor = Constants.Colors.primary
        textField.backgroundColor = .white
        textField.layer.cornerRadius = 22
        textField.layer.borderWidth = 1.0
        textField.layer.borderColor = Constants.Colors.primary.cgColor
        textField.returnKeyType = .search
        
        // Устанавливаем цвет placeholder текста
        textField.attributedPlaceholder = NSAttributedString(
            string: "Find company or ticker",
            attributes: [NSAttributedString.Key.foregroundColor: Constants.Colors.secondary]
        )
        
        // Иконка поиска слева (уменьшенная)
        let searchImageView = UIImageView(image: UIImage(named: "Search"))
        searchImageView.contentMode = .scaleAspectFit
        searchImageView.tintColor = Constants.Colors.secondary
        searchImageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        searchImageView.tag = 100 // Тег для поиска иконки
        
        let leftView = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        leftView.addSubview(searchImageView)
        searchImageView.center = leftView.center
        
        textField.leftView = leftView
        textField.leftViewMode = .always
        return textField
    }()
    
    private let stocksLabel: UILabel = {
        let label = UILabel()
        label.text = "Stocks"
        label.font = Constants.Fonts.title
        label.textColor = Constants.Colors.primary
        return label
    }()
    
    private let favouriteLabel: UILabel = {
        let label = UILabel()
        label.text = "Favourite"
        label.font = Constants.Fonts.subtitle
        label.textColor = Constants.Colors.secondary
        return label
    }()
    
    private let labelsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = Constants.Layout.largeSpacing
        stackView.distribution = .fill
        return stackView
    }()
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .white
        tableView.separatorStyle = .none
        tableView.rowHeight = 80
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .systemBlue
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupTableView()
        setupSearchBar()
        setupLabels()
        loadStocks()
    }
    
    deinit {
        tableView.removeObserver(self, forKeyPath: "contentOffset")
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "contentOffset" {
            handleScroll()
        }
    }
    
    private func handleScroll() {
        let offset = tableView.contentOffset.y
        let isScrolling = offset > 0
        UIView.animate(withDuration: 0.3) {
            self.searchTextField.alpha = isScrolling ? 0 : 1
        }
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(searchTextField)
        view.addSubview(labelsStackView)
        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        
        labelsStackView.addArrangedSubview(stocksLabel)
        labelsStackView.addArrangedSubview(favouriteLabel)
    }
    
    private func setupConstraints() {
        searchTextField.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(44)
        }
        
        labelsStackView.snp.makeConstraints { make in
            make.top.equalTo(searchTextField.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(16)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(labelsStackView.snp.bottom).offset(16)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(StockTableViewCell.self, forCellReuseIdentifier: StockTableViewCell.identifier)
        
        // Добавляем обработчик скролла для скрытия поля поиска
        tableView.addObserver(self, forKeyPath: "contentOffset", options: [.new, .old], context: nil)
    }
    
    private func setupSearchBar() {
        searchTextField.delegate = self
        
        // Добавляем обработчик нажатия на поле поиска
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(searchTextFieldTapped))
        searchTextField.addGestureRecognizer(tapGesture)
        searchTextField.isUserInteractionEnabled = true
    }
    
    private func setupLabels() {
        let stocksTap = UITapGestureRecognizer(target: self, action: #selector(stocksLabelTapped))
        let favouriteTap = UITapGestureRecognizer(target: self, action: #selector(favouriteLabelTapped))
        
        stocksLabel.addGestureRecognizer(stocksTap)
        favouriteLabel.addGestureRecognizer(favouriteTap)
        
        stocksLabel.isUserInteractionEnabled = true
        favouriteLabel.isUserInteractionEnabled = true
    }
    
    private func loadStocks() {
        activityIndicator.startAnimating()
        
        StocksService.shared.fetchStocks { [weak self] result in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let stocks):
                    self?.allStocks = stocks.map { stock in
                        var mutableStock = stock
                        mutableStock.isFavorite = FavoritesManager.shared.isFavorite(stock.ticker)
                        return mutableStock
                    }
                    self?.filteredStocks = self?.allStocks ?? []
                    self?.tableView.reloadData()
                    
                case .failure(let error):
                    print("Failed to load stocks: \(error)")
                    // Показываем ошибку пользователю
                    self?.showError("Не удалось загрузить акции. Попробуйте позже.")
                }
            }
        }
    }
    
    @objc private func stocksLabelTapped() {
        isShowingFavorites = false
        updateLabelsAppearance()
        updateStocksDisplay()
    }
    
    @objc private func favouriteLabelTapped() {
        isShowingFavorites = true
        updateLabelsAppearance()
        updateStocksDisplay()
    }
    
    @objc private func searchTextFieldTapped() {
        let searchVC = SearchViewController()
        searchVC.allStocks = allStocks
        searchVC.modalPresentationStyle = .fullScreen
        searchVC.onSearchSelected = { [weak self] searchText in
            self?.searchTextField.text = searchText
            self?.searchText = searchText
            self?.isShowingFavorites = false
            self?.updateLabelsAppearance()
            self?.updateStocksDisplay()
        }
        searchVC.onDismiss = { [weak self] in
        }
        present(searchVC, animated: true)
    }
    
    private func updateLabelsAppearance() {
        UIView.animate(withDuration: 0.3) {
            if self.isShowingFavorites {
                self.stocksLabel.font = Constants.Fonts.subtitle
                self.stocksLabel.textColor = Constants.Colors.secondary
                self.favouriteLabel.font = Constants.Fonts.title
                self.favouriteLabel.textColor = Constants.Colors.primary
            } else {
                self.stocksLabel.font = Constants.Fonts.title
                self.stocksLabel.textColor = Constants.Colors.primary
                self.favouriteLabel.font = Constants.Fonts.subtitle
                self.favouriteLabel.textColor = Constants.Colors.secondary
            }
        }
    }
    
    private func updateStocksDisplay() {
        if isShowingFavorites {
            filteredStocks = FavoritesManager.shared.getFavoriteStocks(from: allStocks)
        } else {
            filteredStocks = allStocks.filter { stock in
                if searchText.isEmpty { return true }
                return stock.name.localizedCaseInsensitiveContains(searchText) ||
                       stock.ticker.localizedCaseInsensitiveContains(searchText)
            }
        }
        tableView.reloadData()
    }
    
    private func toggleFavorite(for ticker: String) {
        FavoritesManager.shared.toggleFavorite(for: ticker)
        
        // Обновляем состояние в массивах
        if let index = allStocks.firstIndex(where: { $0.ticker == ticker }) {
            allStocks[index].isFavorite.toggle()
        }
        
        if let index = filteredStocks.firstIndex(where: { $0.ticker == ticker }) {
            filteredStocks[index].isFavorite.toggle()
        }
        
        updateStocksDisplay()
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredStocks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: StockTableViewCell.identifier, for: indexPath) as? StockTableViewCell else {
            return UITableViewCell()
        }
        
        let stock = filteredStocks[indexPath.row]
        let isAlternateRow = indexPath.row % 2 == 0
        cell.configure(with: stock, isAlternateRow: isAlternateRow)
        cell.onFavoriteTapped = { [weak self] ticker in
            self?.toggleFavorite(for: ticker)
        }
        
        return cell
    }
}

extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

extension ViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let newText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        searchText = newText
        updateStocksDisplay()
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        searchText = ""
        updateStocksDisplay()
        return true
    }
}

