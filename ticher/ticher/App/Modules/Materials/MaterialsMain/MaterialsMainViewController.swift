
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
    
    // MARK: - Subview Properties
    
    private lazy var backingView = BackingView(
        contentView: tableView,
        errorView: nil,
        emptyView: SearchEmptyView().then {
            $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onEmptyViewTapped)))
        },
        loadingView: nil
    )
    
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
            backingView
        }
    }

    private func makeConstraints() {
        backingView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview()
        }
    }
    
    private func obtainData() {
        configureMaterials()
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
    
    private func configureMaterials() {
        var rows = [TableRowRepresentable]()
        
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
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
}

// MARK: - TableViewEventsRespondable

extension MaterialsMainViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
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


