
import UIKit
import FloatingPanel

final class AccountCreatedViewController: UIViewController {
    private lazy var contentView = AccountCreatedView().then {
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

extension AccountCreatedViewController: AccountCreatedDelegate {
    func onStartTapped() {
        let viewController = OnboardingViewController()
        navigationController?.pushViewController(viewController, animated: true)
    }
}
