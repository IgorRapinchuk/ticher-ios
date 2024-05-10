
import UIKit
import Moya
import AuthenticationServices


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .violet,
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "close"),
            style: .plain,
            target: self,
            action: #selector(tapCloseButton)
        )
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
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
