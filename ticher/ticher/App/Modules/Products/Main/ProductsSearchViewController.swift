
import UIKit
import SnapKit
import FloatingPanel

private extension Appearance {
    var searchBarCornerRadius: CGFloat { 10 }
}

private extension Grid {
    var space60: CGFloat { 60 }
}

protocol ProductsSearchViewControllerDelegate: AnyObject {
    func openRecordingScreen(productId: Int)
    func openDeleteScreen(productId: Int)
    func updateFavourites()
    func updateFoodEvents()
}

final class ProductsSearchViewController: UIViewController {
    weak var delegate: ProductsSearchViewControllerDelegate?
    
    private lazy var backingView = BackingView(
        contentView: tableView,
        errorView: nil,
        emptyView: SearchEmptyView().then {
            $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onEmptyViewTapped)))
        },
        loadingView: nil
    )
    
    private lazy var searchBar = UISearchBar().then {
        $0.delegate = self
        $0.searchTextField.tintColor = .bgGray
        $0.searchTextField.layer.cornerRadius = appearance.searchBarCornerRadius
        $0.backgroundImage = UIImage()
        
        $0.searchTextField.textColor = .black
        $0.searchTextField.font = UIFont(font: FontFamily.Geologica.medium, size: 13)
        $0.searchTextField.attributedPlaceholder = NSAttributedString.init(string: "Поиск по названию или баркоду", attributes: [NSAttributedString.Key.font : UIFont(font: FontFamily.Geologica.medium, size: 13)])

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
    
    private lazy var tableViewDirector = TableViewDirector(tableView: tableView)
    
    private var isOpenFirst = true
    var products = [ProductDTO]()
    
    private var currentDate: Date
    private var foodSection: FoodSections
    private let productsNetwork = ProductsNetwork()
    private var type: ProductsType = .all
    private var locationProductId: Int?
    private var throttler = CallDebouncer(delay: 1)
    
    private var offset: Int = .zero
    private var limit: Int = 20
    
    init(currentDate: Date, foodSection: FoodSections) {
        self.currentDate = currentDate
        self.foodSection = foodSection
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        addSubviews()
        makeConstraints()
        obtainProducts(isOffsetReload: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        prepareNavigationBar()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard isOpenFirst else { return }
        isOpenFirst.toggle()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    private func prepareNavigationBar() {
        navigationController?.setNavigationBarHidden(true, animated: true)
        navigationItem.hidesBackButton = true
        navigationItem.rightBarButtonItems = []
    }

    private func addSubviews() {
        view.add {
            searchBar
            backingView
        }
    }

    private func makeConstraints() {
        searchBar.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space16)
            $0.leading.trailing.equalToSuperview().inset(grid.space12)
            $0.height.equalTo(50)
        }
        
        backingView.snp.makeConstraints {
            $0.top.equalTo(searchBar.snp.bottom).offset(grid.space16)
            $0.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview()
        }
    }
    
    private func reloadData() {
        if products.isEmpty && searchBar.text?.isEmpty != true {
            let viewModel: SearchEmptyView.ViewModel
            switch type {
            case .all:
                viewModel = SearchEmptyView.ViewModel(title: "Мы на нашли такого продукта, вы можете добавить его сами", buttonTitle: "Добавить свой продукты")
            case .myProducts:
                viewModel = SearchEmptyView.ViewModel(title: "Нет созданных продуктых")
            case .favourites:
                viewModel = SearchEmptyView.ViewModel(title: "Нет избранных продуктов")
            }
            backingView.showEmpty(with: viewModel)
        } else {
            let tableRows = products.enumerated().compactMap { (index, model) in
                return TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: index,
                        title: model.brand?.name == nil 
                        ? "\(model.name)"
                        : "\(model.name), \(model.brand?.name ?? "")",
                        caloriesTitle: "100\(model.getUnitValue()) · \(model.calories) ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                )
            }
            
            let tableSection = TableSection(rows: tableRows)
            tableViewDirector.update(with: [tableSection])
            backingView.showContent()
        }
    }
    
    @objc private func onClearTapped() { 
        searchBar.text = ""
    }
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
    
    // MARK: - Public Methods
    
    func getUpdateProduct() -> CreateProduct? {
        guard let product = products[safe: locationProductId ?? .zero] else { return nil }
        
        return CreateProduct(
            name: product.name,
            typeId: product.type == "home" ? .zero : 1,
            type: product.type,
            brand: CreateBrand(id: product.brand?.id ?? .zero, name: product.brand?.name ?? ""),
            countryId: product.country?.id,
            countryName: product.country?.name,
            barcode: product.barcode,
            unitId: product.unit == "g" ? .zero : 1,
            unit: product.unit,
            calories: product.calories,
            proteins: product.proteins,
            fats: product.fats,
            carbohydrates: product.carbohydrates
        )
    }
    
    func obtainProducts(isOffsetReload: Bool) {
        if isOffsetReload {
            offset = .zero
        }
        showSpinner()
        productsNetwork.getProducts(
            offset: offset,
            limit: limit,
            search: searchBar.text ?? "",
            type: type.getString()
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(products):
                self?.products.append(contentsOf: products.items)
                self?.reloadData()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    func selectSegmnt(type: ProductsType) {
        products.removeAll()
        self.type = type
        switch type {
        case .all:
            obtainProducts(isOffsetReload: true)
        case .myProducts:
            obtainProducts(isOffsetReload: true)
            searchBar.resignFirstResponder()
        case .favourites:
            obtainProducts(isOffsetReload: true)
            searchBar.resignFirstResponder()
        }
    }
}

// MARK: - UISearchBarDelegate

extension ProductsSearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        throttler.throttle { [weak self] in
            DispatchQueue.main.async {
                self?.products.removeAll()
                self?.obtainProducts(isOffsetReload: true)
            }
        }
    }
}

// MARK: - TableViewEventsRespondable

extension ProductsSearchViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        showSpinner()
        productsNetwork.getPortions(
            id: products[index].id
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(portion):
                guard let self = self else { return }
                let viewController = ProductDetailsViewController(
                    foodSection: foodSection,
                    product: self.products[index],
                    currentDate: currentDate,
                    portionId: portion.first?.id ?? .zero
                )
                viewController.delegate = self
                let floatingPanel = MainFloatingPanel<FullInitialState>(
                    surfaceAppearance: SurfaceAppearance().then {
                        $0.backgroundColor = .bgGray
                    }
                )
                floatingPanel.set(contentViewController: viewController)
                present(floatingPanel, animated: true, completion: nil)
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    func tableWillDisplay(_ scrollView: UITableView, index: Int) {
        if index == offset + 19 {
            offset += 19
            obtainProducts(isOffsetReload: false)
        }
    }
}

// MARK: - ProductDetailsViewDelegate

extension ProductsSearchViewController: ProductDetailsViewDelegate {
    func updateFavourites() {
        products.removeAll()
        obtainProducts(isOffsetReload: true)
    }
    
    func updateFoodEvents(isDismissSearch: Bool) {
        if isDismissSearch {
            dismiss(animated: true)
        }
        delegate?.updateFoodEvents()
    }
}

// MARK: - SearchEmptyViewDelegate

extension ProductsSearchViewController: SearchEmptyViewDelegate {
    func onButtonTapped() {
        
    }
}

// MARK: - SearchedProductCellEventsRespondable

extension ProductsSearchViewController: SearchedProductCellEventsRespondable {
    func menuTapped(id: Int) {
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type = .settingsMyProduct
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: products[safe: id]?.status == "private"
            ? [
                SelectableModalView.SelectableType(
                    title: "Редактировать",
                    image: UIImage(named: "editFoodDairy") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Удалить",
                    image: UIImage(named: "deleteFoodDairy") ?? UIImage()
                )
            ]
            : [
                SelectableModalView.SelectableType(
                    title: "Удалить",
                    image: UIImage(named: "deleteFoodDairy") ?? UIImage()
                )
            ],
            titleButton: nil,
            isNeedCheckbox: false
        )
        self.locationProductId = id
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - SelectableModalViewViewDelegate

extension ProductsSearchViewController: SelectableModalViewViewDelegate {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int) {
        switch id {
        case .zero:
            products[safe: locationProductId ?? .zero]?.status == "private"
            ? delegate?.openRecordingScreen(productId: products[safe: locationProductId ?? .zero]?.id ?? .zero)
            : delegate?.openDeleteScreen(productId: products[safe: locationProductId ?? .zero]?.id ?? .zero)
        case 1:
            delegate?.openDeleteScreen(productId: products[safe: locationProductId ?? .zero]?.id ?? .zero)
        default:
            break
        }
    }
}
