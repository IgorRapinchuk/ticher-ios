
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
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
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

// MARK: - Network

private extension RegistrationRoleViewController {

}

// MARK: - RegistrationRoleViewEventsRespondable

extension RegistrationRoleViewController: RegistrationRoleViewEventsRespondable {
    func onSignInButtonTap() {
    }
    
    func onContinueButtonTap() {
    }
}
