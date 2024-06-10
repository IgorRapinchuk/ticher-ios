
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

final class RegistrationRoleViewController: UIViewController {
    
    // MARK: - Subview Properties
    
    private let contentView = RegistrationRoleView()
    
    // MARK: - Private Properties
    
    private var role: Role?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.setSelected(role: .client, isSelected: true)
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
        navigationController?.topViewController?.navigationItem.hidesBackButton = true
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

// MARK: - RegistrationRoleViewEventsRespondable

extension RegistrationRoleViewController: RegistrationRoleViewEventsRespondable {
    func setRole(_ role: Role) {
        self.role = role
    }
    
    func onSignInButtonTap() {
        dismiss(animated: false) { [weak self] in
            guard let viewController = (UIApplication.shared.keyWindow?.rootViewController as? MainNavigationController)?.viewControllers.first else { return }
            let navigationController = MainNavigationController(rootViewController: SignInViewController())
            viewController.present(navigationController, animated: true)
        }
        let viewController = SignInViewController()
        let navigationController = MainNavigationController(rootViewController: viewController)
        present(navigationController, animated: true)
    }
    
    func onContinueButtonTap() {
        let viewController = RegistrationPrivateInfoViewController(role: role ?? .client)
        navigationController?.pushViewController(viewController, animated: false)
    }
}
