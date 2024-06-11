
import UIKit
import Moya
import AuthenticationServices


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .white,
            barTintColor: .violet,
            textColor: .clear,
            isTranslucent: false,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class RegistrationPrivateInfoViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = RegistrationPrivateInfoView()
    
    // MARK: - Init
    
    init(role: Role) {
        self.role = role
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private var user: User?
    private let role: Role
    private let authorizationNetwork = AuthorizationNetwork()
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "close"),
            style: .plain,
            target: self,
            action: #selector(tapCloseButton)
        )
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    @objc private func tapCloseButton() {
        dismiss(animated: true)
    }
}

// MARK: - Network

private extension RegistrationPrivateInfoViewController {
    private func obtainRegister() {
        guard let user = user else { return }
        showSpinner()
        authorizationNetwork.registration(user: user) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case .success(let user):
                let user = user
                TokenKeychainStorage.accessToken = user.accessToken
                TokenKeychainStorage.refreshToken = user.refreshToken
                TokenKeychainStorage.clientID = user.clientId
                TokenKeychainStorage.userID = "\(user.userId)"
                let viewController = AccountCreatedViewController()
                self?.navigationController?.pushViewController(viewController, animated: true)
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - RegistrationPrivateInfoViewEventsRespondable

extension RegistrationPrivateInfoViewController: RegistrationPrivateInfoViewEventsRespondable {
    
    func onSignInButtonTap() {
        dismiss(animated: false) { [weak self] in
            guard let viewController = (UIApplication.shared.keyWindow?.rootViewController as? MainNavigationController)?.viewControllers.first else { return }
            let navigationController = MainNavigationController(rootViewController: SignInViewController())
            viewController.present(navigationController, animated: true)
        }
    }
    
    func onContinueButtonTap(user: User) {
        self.user = user
        self.user?.role = role
        obtainRegister()
    }
}
