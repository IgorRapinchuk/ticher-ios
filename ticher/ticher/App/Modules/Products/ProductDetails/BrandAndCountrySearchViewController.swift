
import UIKit
import SnapKit
import FloatingPanel

private extension Appearance {
    var searchBarCornerRadius: CGFloat { 10 }
}

private extension Grid {
    var space60: CGFloat { 60 }
}

protocol BrandAndCountrySearchViewControllerDelegate: AnyObject {
    func didTapView(type: BrandAndCountrySearchViewController.ScreenType, id: Int, name: String)
}

final class BrandAndCountrySearchViewController: UIViewController {
    // MARK: - Types
    
    enum ScreenType {
        case country
        case brand
    }
        
    weak var delegate: BrandAndCountrySearchViewControllerDelegate?
    var type: ScreenType?
    
    // MARK: - Subviews
    
    private lazy var backingView = BackingView(
        contentView: tableView,
        errorView: nil,
        emptyView: SearchEmptyView().then {
            $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onEmptyViewTapped)))
        },
        loadingView: nil
    )
    
    private lazy var navigationView = CustomNavigationView().then {
        $0.configure(with: CustomNavigationView.ViewModel(
            title: type == .brand ? "Название производителя" : "Страна покупки",
            titleColor: .black,
            backTintColor: .lightGray,
            isBackButtonHidden: true,
            closeTintColor: .lightGray
        ))
    }
    
    private lazy var searchBar = UISearchBar().then {
        $0.delegate = self
        $0.searchTextField.tintColor = .bgGray
        $0.searchTextField.layer.cornerRadius = appearance.searchBarCornerRadius
        $0.backgroundImage = UIImage()
        
        $0.searchTextField.textColor = .black
        $0.searchTextField.font = UIFont(font: FontFamily.Geologica.medium, size: 13)
        $0.searchTextField.attributedPlaceholder = NSAttributedString.init(string: "...", attributes: [NSAttributedString.Key.font : UIFont(font: FontFamily.Geologica.medium, size: 13)])

        $0.searchTextField.leftView = UIImageView(image: UIImage(named: "search")?.withTintColor(.lightGray))
        let button = UIButton().then {
            $0.contentMode = .right
            $0.setImage(UIImage(named: "close16"), for: .normal)
            $0.addTarget(self, action: #selector(onClearTapped), for: .touchUpInside)
        }
        $0.searchTextField.rightView = button
        $0.searchTextField.rightViewMode = .whileEditing
    }
    
    private lazy var tableView = UITableView().then {
        $0.showsVerticalScrollIndicator = false
        $0.separatorStyle = .none
        $0.backgroundColor = .clear
        $0.keyboardDismissMode = .onDrag
        $0.contentInsetAdjustmentBehavior = .never
        if #available(iOS 15, *) {
            $0.sectionHeaderTopPadding = .zero
        }
    }
    
    private var countries = [ProductCountryDTO]()
    private var brand = [ProductBrandDTO]()
    
    private var selectedId: Int?
    
    private lazy var tableViewDirector = TableViewDirector(tableView: tableView)
    
    private let productsNetwork = ProductsNetwork()
    private var throttler = CallDebouncer(delay: 0.5)
    
    private var offset: Int = .zero
    private var limit: Int = 20
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        addSubviews()
        makeConstraints()
        if type == .brand {
            searchBar.becomeFirstResponder()
        } else {
            obtainCountry()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        prepareNavigationBar()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    private func prepareNavigationBar() {
        navigationController?.setNavigationBarHidden(true, animated: true)
        navigationItem.hidesBackButton = true
        navigationItem.rightBarButtonItems = []
    }

    private func addSubviews() {
        view.add {
            navigationView
            searchBar
            backingView
        }
    }

    private func makeConstraints() {
        navigationView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview()
        }
        
        searchBar.snp.makeConstraints {
            $0.top.equalTo(navigationView.snp.bottom).offset(grid.space16)
            $0.leading.trailing.equalToSuperview().inset(grid.space12)
            $0.height.equalTo(50)
        }
        
        backingView.snp.makeConstraints {
            $0.top.equalTo(searchBar.snp.bottom).offset(grid.space16)
            $0.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview()
        }
    }
    
    func flag(from country:String) -> String {
        let base : UInt32 = 127397
        var s = ""
        for v in country.uppercased().unicodeScalars {
            s.unicodeScalars.append(UnicodeScalar(base + v.value)!)
        }
        return s
    }
    
    private func reloadData() {
        switch type {
        case .country:
            let tableRows = countries.enumerated().compactMap { (index, model) in
                return TableRow<BrandAndCountrySearchCell>(
                    viewModel: BrandAndCountrySearchCell.ViewModel(
                        id: model.id,
                        title: "\(flag(from: model.code)) \(model.name)",
                        isSelected: selectedId == model.id
                    )
                )
            }
            
            let tableSection = TableSection(rows: tableRows)
            tableViewDirector.update(with: [tableSection])
            backingView.showContent()
        case .brand:
            let tableRows = brand.enumerated().compactMap { (index, model) in
                return TableRow<BrandAndCountrySearchCell>(
                    viewModel: BrandAndCountrySearchCell.ViewModel(
                        id: model.id,
                        title: "\(model.name)",
                        isSelected: selectedId == model.id
                    )
                )
            }
            
            let tableSection = TableSection(rows: tableRows)
            tableViewDirector.update(with: [tableSection])
            backingView.showContent()
        case nil:
            break
        }
    }
    
    @objc private func onClearTapped() { 
        searchBar.text = ""
    }
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
    
    // MARK: - Private Methods
    
    private func obtainBrand() {
        showSpinner()
        productsNetwork.getBrands(
            offset: offset,
            limit: limit,
            search: searchBar.text ?? ""
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(brand):
                self?.brand.append(contentsOf: brand.items)
                self?.reloadData()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func obtainCountry() {
        showSpinner()
        productsNetwork.getCountries(
            search: searchBar.text ?? ""
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(countries):
                self?.countries = countries
                self?.reloadData()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - UISearchBarDelegate

extension BrandAndCountrySearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        throttler.throttle { [weak self] in
            DispatchQueue.main.async {
                self?.brand.removeAll()
                self?.countries.removeAll()
                self?.type == .brand ? self?.obtainBrand() : self?.obtainCountry()
            }
        }
    }
}

// MARK: - CustomNavigationViewEventsRespondable

extension BrandAndCountrySearchViewController: CustomNavigationViewEventsRespondable {
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onCloseButtonTapped() {
        view.endEditing(true)
        dismiss(animated: true)
    }
}

// MARK: - TableViewEventsRespondable

extension BrandAndCountrySearchViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        selectedId = type == .brand ? brand[index].id : countries[index].id
        let name = type == .brand ? brand[index].name : countries[index].name
        delegate?.didTapView(type: type ?? .brand, id: selectedId ?? .zero, name: name)
        dismiss(animated: true)
    }
}
