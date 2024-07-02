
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
    func openRecordingScreen()
    func openDeleteScreen()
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
    private var products = [String]()
    
    private let productsNetwork = ProductsNetwork()
    private var type: ProductsType = .all
    private var selectedFoodId: Int?
    private var throttler = CallDebouncer(delay: 0.5)
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        addSubviews()
        makeConstraints()
        searchBar.becomeFirstResponder()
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
    
    private func processSearch() {
        if 
            let text = searchBar.searchTextField.text,
            text.count > 2,
            type == .all
        {
            obtainProducts()
        } else {
            reloadData()
        }
    }
    
    private func reloadData() {
        if let text = searchBar.searchTextField.text,
           text.count <= 2,
           type == .all
        {
            backingView.showEmpty(with: SearchEmptyView.ViewModel(title: "Минимальная длина символов: 3"))
//        } else if products.isEmpty {
//            let viewModel: SearchEmptyView.ViewModel
//            switch type {
//            case .all:
//                viewModel = SearchEmptyView.ViewModel(title: "Мы на нашли такого продукта, вы можете добавить его сами", buttonTitle: "Добавить свой продукты")
//            case .myProducts:
//                viewModel = SearchEmptyView.ViewModel(title: "Нет созданных продуктых")
//            case .favourites:
//                viewModel = SearchEmptyView.ViewModel(title: "Нет избранных продуктов")
//            }
//            backingView.showEmpty(with: viewModel)
        } else {
            // TODO: - Убрать мок
            let tableRows: [TableRow<SearchedProductCell>] = [
                TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: .zero,
                        title: "Творог фермерский 0%, Савушкин продукт",
                        caloriesTitle: "200г · 245 ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                ),
                TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: .zero,
                        title: "Творог фермерский 0%, Савушкин продукт",
                        caloriesTitle: "200г · 245 ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                ),
                TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: .zero,
                        title: "Творог фермерский 0%, Савушкин продукт",
                        caloriesTitle: "200г · 245 ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                ),
                TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: .zero,
                        title: "Творог фермерский 0%, Савушкин продукт",
                        caloriesTitle: "200г · 245 ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                ),
                TableRow<SearchedProductCell>(
                    viewModel: SearchedProductCell.ViewModel(
                        id: .zero,
                        title: "Творог фермерский 0%, Савушкин продукт",
                        caloriesTitle: "200г · 245 ккал",
                        isMenuButtonHidden: type != .myProducts
                    )
                )
            ]
            
            let tableSection = TableSection(rows: tableRows)
            tableViewDirector.update(with: [tableSection])
            backingView.showContent()
        }
    }
    
    private func obtainProducts() {
        // TODO: - Добавить запросы
        reloadData()
    }
    
    @objc private func onClearTapped() { 
        searchBar.text = ""
    }
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
    
    // MARK: - Public Methods
    
    func selectSegmnt(type: ProductsType) {
        self.type = type
        switch type {
        case .all:
            searchBar.becomeFirstResponder()
        case .myProducts:
            obtainProducts()
            searchBar.resignFirstResponder()
        case .favourites:
            obtainProducts()
            searchBar.resignFirstResponder()
        }
        reloadData()
    }
}

// MARK: - UISearchBarDelegate

extension ProductsSearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        throttler.throttle { [weak self] in
            DispatchQueue.main.async {
                self?.processSearch()
            }
        }
    }
}

// MARK: - TableViewEventsRespondable

extension ProductsSearchViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        let viewController = ProductDetailsViewController(title: "Творог обезжиренный")
        let floatingPanel = MainFloatingPanel<FullInitialState>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .bgGray
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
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
        viewController.type = .settings
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: [
                SelectableModalView.SelectableType(
                    title: "Редактировать",
                    image: UIImage(named: "editFoodDairy") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Удалить",
                    image: UIImage(named: "deleteFoodDairy") ?? UIImage()
                )
            ],
            titleButton: nil,
            isNeedCheckbox: false
        )
        self.selectedFoodId = id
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
            delegate?.openRecordingScreen()
        case 1:
            delegate?.openDeleteScreen()
        default:
            break
        }
    }
}
