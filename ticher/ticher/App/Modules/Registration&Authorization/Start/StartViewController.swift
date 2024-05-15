
import UIKit
import FloatingPanel

final class StartViewController: UIViewController, StartViewControllerProtocol {
    private lazy var contentView = StartView().then {
        $0.delegate = self
    }
    private lazy var backingView = BackingView(
        contentView: contentView,
        errorView: nil,
        emptyView: nil,
        loadingView: nil
    )
        
    // MARK: - Public Properties
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
        
    override func loadView() {
        view = backingView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        backingView.showContent()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
}

// MARK: - StartViewDelegate

extension StartViewController: StartViewDelegate {
    func onHasAccountTapped() {
        let viewController = SignInViewController()
        let navigationController = MainNavigationController(rootViewController: viewController)
        present(navigationController, animated: true)
    }
    
    func onCreateAccountTapped() {
        let viewController = RegistrationRoleViewController()
        let navigationController = MainNavigationController(rootViewController: viewController)
        present(navigationController, animated: true)
    }
}
