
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

final class SignInViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = SignInView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private var user: User?
    private let authorizationNetwork = AuthorizationNetwork()
    private let onboardingNetwork = OnboardingNetwork()
    private var userProfile: UserProfileDTO?
    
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
    
    private func obtainUserProfile() {
        showSpinner()
        onboardingNetwork.getUserProfile() { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(userProfile):
                if userProfile.isOnboarded {
                    let viewController = TabBarController()
                    self?.navigationController?.setViewControllers([viewController], animated: false)
                    UserStorage.isPremiumVersion = userProfile.isPaid
                    UserStorage.isMale = userProfile.userOnboarding?.gender == 1
                } else {
                    let viewController = OnboardingViewController()
                    self?.navigationController?.pushViewController(viewController, animated: true)
                }
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - Network

private extension SignInViewController {
    private func obtainAuthorization() {
        guard let user = user else { return }
        showSpinner()
        authorizationNetwork.login(email: user.email, password: user.password) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case .success(let user):
                let user = user
                TokenKeychainStorage.accessToken = user.accessToken
                TokenKeychainStorage.refreshToken = user.refreshToken
                TokenKeychainStorage.clientID = user.clientId
                TokenKeychainStorage.userID = "\(user.userId)"
                self?.obtainUserProfile()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - SignInViewEventsRespondable

extension SignInViewController: SignInViewEventsRespondable {
    func onTapRemindPassword() {
        let viewController = RecoveryPasswordController()
        self.navigationController?.pushViewController(viewController, animated: false)
    }
    
    func onSignInButtonTap(user: User) {
        self.user = user
        obtainAuthorization()
    }
    
    func onRegisterButtonTap() {
        dismiss(animated: false) { [weak self] in
            guard let viewController = (UIApplication.shared.keyWindow?.rootViewController as? MainNavigationController)?.viewControllers.first else { return }
            let navigationController = MainNavigationController(rootViewController: RegistrationRoleViewController())
            viewController.present(navigationController, animated: true)
        }
    }
}
