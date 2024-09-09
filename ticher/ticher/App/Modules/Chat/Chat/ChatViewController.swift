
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

final class ChatViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private lazy var contentView = ChatView()
    
    private lazy var backingView = BackingView(
        contentView: contentView,
        errorView: nil,
        emptyView: nil,
        loadingView: nil
    )
        
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    override func loadView() {
        view = backingView
    }
        
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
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
    
    private func obtainData() {
        configureChats()
    }
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    private func configureChats() {
        var rows = [TableRowRepresentable]()
        
        rows.append(TableRow<MessageCell>(viewModel: MessageCell.ViewModel(
            isMyMessage: false,
            message: NSAttributedString(string: "привет как дела что делаешь"),
            emoji: UIImage(named: "emoji") ?? UIImage(),
            date: "13:45"
        )))
        
        let tableSection = TableSection(rows: rows)
        
        contentView.configure(with: ChatView.ViewModel(
            tableSection: [tableSection],
            navigationViewModel: ChatNavigationView.ViewModel(
                image: UIImage(named: "exampleChatAvatar") ?? UIImage(),
                name: "Екатерина Агеева",
                role: "Ваш персональный куратор"
            )
        ))
    }
}

// MARK: - Network

private extension ChatViewController {
    private func obtainChats() {
        // TODO
    }
}


