
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .black,
            barTintColor: .white,
            textColor: .black,
            isTranslucent: true,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class MaterialsMainViewController: UIViewController {
    // MARK: - Types
    
    enum MaterialsType: Int {
        case current
        case completed
    }
    
    // MARK: - Subview Properties
    
    private lazy var backingView = BackingView(
        contentView: tableView,
        errorView: nil,
        emptyView: MaterialsCompletedEmptyView(),
        loadingView: nil
    )
    
    private lazy var segmentControl = MainSegmentControl(items: ["Текущие", "Завершенные"]).then {
        $0.addTarget(self, action: #selector(segmentedValueChanged), for: .valueChanged)
        $0.backgroundColor = .bgGray
        let normalTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.lightGray,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(normalTextAttributes, for:.normal)
        
        let selectedTextAttributes1 = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(selectedTextAttributes1, for:.selected)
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
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let dispatchGroup = DispatchGroup()
    private let materialsNetwork = MaterialsNetwork()
    private var keyboardFloating: KeyboardFloatingPanelController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        if !ScreenInfoStorage.isInfoMaterialsWatched {
            showMaterialsInfo()
            ScreenInfoStorage.isInfoMaterialsWatched = true
        }
        addSubviews()
        makeConstraints()
        obtainData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func addSubviews() {
        view.add {
            segmentControl
            backingView
        }
    }

    private func makeConstraints() {
        segmentControl.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).inset(grid.space16)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        backingView.snp.makeConstraints {
            $0.top.equalTo(segmentControl.snp.bottom).offset(grid.space24)
            $0.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview()
        }
    }
    
    private func obtainData() {
        configureСurrentMaterials()
    }
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.title = "Материалы"
        
        let attrs = [
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 16)!
        ]
        
        UINavigationBar.appearance().titleTextAttributes = attrs
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    private func showMaterialsInfo() {
        let viewController = FoodDiaryInfoViewController(
            model: FoodDiaryInfoView.ViewModel(
                title: "Материалы",
                description: "В этом разделе вы найдете много полезной информации. После подписки у вас будет доступ к уникальному контенту, который недоступен для обычных пользователей. ",
                image: UIImage(named: "foodDiaryInfo") ?? UIImage()
            )
        )
        
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    private func configureСurrentMaterials() {
        var rows = [TableRowRepresentable]()
        
        rows.append(TableRow<MaterialsMainInfoCell>(
            viewModel: MaterialsMainInfoCell.ViewModel(text: "Внимание: Доступ к материалам курса будет открыт до 18 сентября 2024 года")
        ))
        
        rows.append(TableRow<MaterialsMainCell>(
            viewModel: MaterialsMainCell.ViewModel(
                image: UIImage(named: "onboardingStep1") ?? UIImage(),
                isInactive: false,
                versionText: "Бесплатно",
                versionColor: .chat,
                title: "Питание",
                description: "Правильное питание помогает поддерживать..."
            )
        ))
        
        rows.append(TableRow<MaterialsMainCell>(
            viewModel: MaterialsMainCell.ViewModel(
                image: UIImage(named: "onboardingStep2") ?? UIImage(),
                isInactive: true,
                versionText: "Премиум",
                versionColor: .greenPressed,
                title: "Активность",
                description: "Правильная активность помогает поддерживать..."
            )
        ))
        
        rows.append(TableRow<MaterialsMainCell>(
            viewModel: MaterialsMainCell.ViewModel(
                image: UIImage(named: "onboardingStep2") ?? UIImage(),
                isInactive: true,
                versionText: "Бесплатно",
                versionColor: .chat,
                title: "Еще больше материалов",
                description: "Правильное питание помогает поддерживать..."
            )
        ))
        
        let tableSection = TableSection(rows: rows)
        tableViewDirector.update(with: [tableSection])
        backingView.showContent()
    }
    
    private func configureCompletedMaterials() {
        var rows = [TableRowRepresentable]()
        
        rows.append(TableRow<MaterialsCompletedMainCell>(
            viewModel: MaterialsCompletedMainCell.ViewModel(
                image: UIImage(named: "exampleCompletedMaterials") ?? UIImage(),
                isInactive: true,
                dateText: "Доступ до 18.09.2024",
                title: "Сон",
                description: "Гибкая диета, 2 кв. 2024",
                period: "08.07.2024 - 15.07.2024"
            )
        ))
        
        rows.append(TableRow<MaterialsCompletedMainCell>(
            viewModel: MaterialsCompletedMainCell.ViewModel(
                image: UIImage(named: "exampleCompletedMaterials") ?? UIImage(),
                isInactive: false,
                dateText: "Доступ до 18.09.2024",
                title: "Сон",
                description: "Гибкая диета, 2 кв. 2024",
                period: "08.07.2024 - 15.07.2024"
            )
        ))
        
        rows.append(TableRow<MaterialsCompletedMainCell>(
            viewModel: MaterialsCompletedMainCell.ViewModel(
                image: UIImage(named: "exampleCompletedMaterials") ?? UIImage(),
                isInactive: true,
                dateText: "Доступ до 18.09.2024",
                title: "Сон",
                description: "Гибкая диета, 2 кв. 2024",
                period: "08.07.2024 - 15.07.2024"
            )
        ))
        
        // TODO
//        backingView.showEmpty()
//        backingView.emptyView?.configure(with: MaterialsCompletedEmptyView.ViewModel(isInactive: true))
//        return 
        backingView.showContent()
        
        let tableSection = TableSection(rows: rows)
        tableViewDirector.update(with: [tableSection])
    }
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
    
    @objc private func segmentedValueChanged() {
        switch MaterialsType(rawValue: segmentControl.selectedSegmentIndex) {
        case .current:
            configureСurrentMaterials()
        case .completed:
            configureCompletedMaterials()
        case .none:
            break
        }
    }
}

// MARK: - TableViewEventsRespondable

extension MaterialsMainViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        // TODO: - Добавить проверку на какую ячейку нажали
//        showSpinner()
        let viewController = MaterialsDetailsViewController()
        navigationController?.pushViewController(viewController, animated: true)
    }
}

// MARK: - Network

private extension MaterialsMainViewController {
    private func obtainMaterials(group: DispatchGroup? = nil) {
        // TODO
    }
}

// MARK: - InputModalViewDelegate

extension MaterialsMainViewController: InputModalViewDelegate {
    func doneButtonTapped(to value: Int?, id: Int) {
        // TODO
    }
    
    func heightUpdate(to value: CGFloat) {
        keyboardFloating?.updateHeight(height: value)
    }
}


