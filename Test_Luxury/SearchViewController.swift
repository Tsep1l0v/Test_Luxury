import UIKit
import SnapKit

class SearchViewController: UIViewController {
    
    // MARK: - Properties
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
        
        // цвет placeholder текста
        textField.attributedPlaceholder = NSAttributedString(
            string: "Find company or ticker",
            attributes: [NSAttributedString.Key.foregroundColor: Constants.Colors.secondary]
        )
        
        // Иконка поиска слева
        let searchImageView = UIImageView(image: UIImage(named: "Search"))
        searchImageView.contentMode = .scaleAspectFit
        searchImageView.tintColor = Constants.Colors.secondary
        searchImageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        searchImageView.tag = 100
        
        let leftView = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        leftView.addSubview(searchImageView)
        searchImageView.center = leftView.center
        
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        // обработчик нажатия на левую иконку
        let leftViewTap = UITapGestureRecognizer(target: self, action: #selector(leftViewTapped))
        leftView.addGestureRecognizer(leftViewTap)
        leftView.isUserInteractionEnabled = true
        
        return textField
    }()
    
    private let popularRequestsLabel: UILabel = {
        let label = UILabel()
        label.text = "Popular requests"
        label.font = Constants.Fonts.header
        label.textColor = Constants.Colors.primary
        return label
    }()
    
    private let popularRequestsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fill
        return stackView
    }()
    
    private let searchHistoryLabel: UILabel = {
        let label = UILabel()
        label.text = "You've searched for this"
        label.font = Constants.Fonts.header
        label.textColor = Constants.Colors.primary
        return label
    }()
    
    private let searchHistoryStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fill
        return stackView
    }()
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.backgroundColor = .white
        return scrollView
    }()
    
    private let searchResultsTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .white
        tableView.separatorStyle = .none
        tableView.rowHeight = 80
        tableView.showsVerticalScrollIndicator = false
        tableView.isHidden = true // Изначально скрыта
        return tableView
    }()
    
    private let contentView = UIView()
    
    private let popularCompanies = [
        "Apple", "Amazon", "Google", "Tesla", "Microsoft",
        "First Solar", "Alibaba", "Facebook", "Mastercard"
    ]
    
    private let searchHistory = [
        "Nvidia", "Nokia", "Yandex", "GM", "Microsoft",
        "Baidu", "Intel", "AMD", "Visa", "Bank of America"
    ]
    
    var onSearchSelected: ((String) -> Void)?
    var onDismiss: (() -> Void)?
    var allStocks: [Stock] = []
    
    private var filteredStocks: [Stock] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupSearchBar()
        setupTableView()
        setupPopularRequests()
        setupSearchHistory()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        onDismiss?()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(searchTextField)
        view.addSubview(searchResultsTableView)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(popularRequestsLabel)
        contentView.addSubview(popularRequestsStackView)
        contentView.addSubview(searchHistoryLabel)
        contentView.addSubview(searchHistoryStackView)
    }
    
    private func setupConstraints() {
        searchTextField.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(44)
        }
        
        searchResultsTableView.snp.makeConstraints { make in
            make.top.equalTo(searchTextField.snp.bottom).offset(16)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(searchTextField.snp.bottom).offset(16)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        popularRequestsLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        popularRequestsStackView.snp.makeConstraints { make in
            make.top.equalTo(popularRequestsLabel.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        searchHistoryLabel.snp.makeConstraints { make in
            make.top.equalTo(popularRequestsStackView.snp.bottom).offset(32)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        searchHistoryStackView.snp.makeConstraints { make in
            make.top.equalTo(searchHistoryLabel.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().offset(-16)
        }
    }
    
    private func setupSearchBar() {
        searchTextField.delegate = self
        searchTextField.becomeFirstResponder()
        
        changeLeftIconToBack()
        
        let leftViewTap = UITapGestureRecognizer(target: self, action: #selector(leftViewTapped))
        searchTextField.leftView?.addGestureRecognizer(leftViewTap)
        searchTextField.leftView?.isUserInteractionEnabled = true
    }
    
    private func setupTableView() {
        searchResultsTableView.delegate = self
        searchResultsTableView.dataSource = self
        searchResultsTableView.register(StockTableViewCell.self, forCellReuseIdentifier: "StockCell")
    }
    
    private func setupPopularRequests() {
        let companies = Array(popularCompanies.prefix(10))
        let rows = createCompanyRows(from: companies)
        
        for row in rows {
            popularRequestsStackView.addArrangedSubview(row)
        }
    }
    
    private func setupSearchHistory() {
        let companies = Array(searchHistory.prefix(10))
        let rows = createCompanyRows(from: companies)
        
        for row in rows {
            searchHistoryStackView.addArrangedSubview(row)
        }
    }
    
    private func createCompanyRows(from companies: [String]) -> [UIStackView] {
        var rows: [UIStackView] = []
        let companiesPerRow = 5
        
        for i in stride(from: 0, to: companies.count, by: companiesPerRow) {
            let rowCompanies = Array(companies[i..<min(i + companiesPerRow, companies.count)])
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 8
            rowStack.distribution = .fillEqually
            
            for company in rowCompanies {
                let button = createCompanyButton(title: company)
                rowStack.addArrangedSubview(button)
            }
            
            rows.append(rowStack)
        }
        
        return rows
    }
    
    private func createCompanyButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(Constants.Colors.primary, for: .normal)
        button.titleLabel?.font = Constants.Fonts.button
        button.backgroundColor = Constants.Colors.cellBackground
        button.roundCorners(radius: Constants.Layout.buttonCornerRadius)
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        button.addTarget(self, action: #selector(companyButtonTapped(_:)), for: .touchUpInside)
        return button
    }
    
    @objc private func companyButtonTapped(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        onSearchSelected?(title)
        dismiss(animated: true)
    }
    
    @objc private func leftViewTapped() {
        if let leftView = searchTextField.leftView,
           let imageView = leftView.viewWithTag(101) {
            dismiss(animated: true)
        }
    }
    
    private func changeLeftIconToBack() {
        guard let leftView = searchTextField.leftView else { return }
        
        leftView.viewWithTag(100)?.removeFromSuperview()
        
        let backImageView = UIImageView(image: UIImage(named: "Back"))
        backImageView.contentMode = .scaleAspectFit
        backImageView.tintColor = Constants.Colors.primary
        backImageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        backImageView.tag = 101 // Тег для стрелочки назад
        
        leftView.addSubview(backImageView)
        backImageView.center = leftView.center
    }
    
    private func changeLeftIconToSearch() {
        guard let leftView = searchTextField.leftView else { return }
        
        leftView.viewWithTag(101)?.removeFromSuperview()
        
        let searchImageView = UIImageView(image: UIImage(named: "Search"))
        searchImageView.contentMode = .scaleAspectFit
        searchImageView.tintColor = Constants.Colors.secondary
        searchImageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        searchImageView.tag = 100
        
        leftView.addSubview(searchImageView)
        searchImageView.center = leftView.center
    }
    
    private func updateRightView() {
        if let text = searchTextField.text, !text.isEmpty {
            let clearButton = UIButton(type: .system)
            clearButton.setImage(UIImage(named: "Close"), for: .normal)
            clearButton.tintColor = .black
            clearButton.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
            clearButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
            clearButton.addTarget(self, action: #selector(clearButtonTapped), for: .touchUpInside)
            
            searchTextField.rightView = clearButton
            searchTextField.rightViewMode = .always
        } else {
            searchTextField.rightView = nil
            searchTextField.rightViewMode = .never
        }
    }
    
    @objc private func clearButtonTapped() {
        searchTextField.text = ""
        updateRightView()
        searchTextField.becomeFirstResponder()
        showPopularAndHistory()
    }
    
    private func filterStocks(with searchText: String) {
        if searchText.isEmpty {
            filteredStocks = []
            showPopularAndHistory()
        } else {
            filteredStocks = allStocks.filter { stock in
                stock.name.localizedCaseInsensitiveContains(searchText) ||
                stock.ticker.localizedCaseInsensitiveContains(searchText)
            }
            showSearchResults()
        }
    }
    
    private func showSearchResults() {
        searchResultsTableView.isHidden = false
        scrollView.isHidden = true
        searchResultsTableView.reloadData()
    }
    
    private func showPopularAndHistory() {
        searchResultsTableView.isHidden = true
        scrollView.isHidden = false
    }
}

extension SearchViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredStocks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "StockCell", for: indexPath) as! StockTableViewCell
        let stock = filteredStocks[indexPath.row]
        cell.configure(with: stock, isAlternateRow: indexPath.row % 2 == 0)
        return cell
    }
}

extension SearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let stock = filteredStocks[indexPath.row]
        onSearchSelected?(stock.name)
        dismiss(animated: true)
    }
}

extension SearchViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard let searchText = textField.text, !searchText.isEmpty else { return false }
        onSearchSelected?(searchText)
        dismiss(animated: true)
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        DispatchQueue.main.async {
            self.updateRightView()
        }
        
        let newText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        filterStocks(with: newText)
        
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        updateRightView()
    }
}
