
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

final class AllChatsViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private lazy var backingView = BackingView(
        contentView: tableView,
        errorView: nil,
        emptyView: nil,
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
        
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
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
            $0.top.equalTo(view.safeAreaLayoutGuide).inset(grid.space16)
            $0.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview()
        }
    }
    
    private func obtainData() {
        configureChats()
    }
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.title = "Чат"
        
        let attrs = [
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 16)!
        ]
        
        UINavigationBar.appearance().titleTextAttributes = attrs
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    private func configureChats() {
        var rows = [TableRowRepresentable]()
        
        rows.append(TableRow<AllChatsCell>(
            viewModel: AllChatsCell.ViewModel(
                image: UIImage(named: "exampleChatAvatar") ?? UIImage(),
                name: "Екатерина Агеева",
                message: "Здравствуйте, я могу узнать фвыфывыфв",
                date: "17.04.2024",
                countMessage: "2",
                role: .curator
            )
        ))
        
        rows.append(TableRow<AllChatsCell>(
            viewModel: AllChatsCell.ViewModel(
                image: UIImage(named: "exampleChatAvatar") ?? UIImage(),
                name: "Екатерина Агеева",
                message: "Здравствуйте, я могу узнать фвыфывыфв",
                date: "17.04.2024",
                countMessage: "2",
                role: .curator
            )
        ))
        
        backingView.showContent()
        
        let tableSection = TableSection(rows: rows)
        tableViewDirector.update(with: [tableSection])
    }
    
    @objc private func onEmptyViewTapped() {
        view.endEditing(true)
    }
}

// MARK: - TableViewEventsRespondable

extension AllChatsViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        // TODO: - Добавить проверку на какую ячейку нажали
//        showSpinner()
    }
}

// MARK: - Network

private extension AllChatsViewController {
    private func obtainChats() {
        // TODO
    }
}


