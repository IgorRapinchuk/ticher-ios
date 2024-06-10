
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

final class RecoveryPasswordController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = RecoveryPasswordView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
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

private extension RecoveryPasswordController {
    private func sendOtp(email: String) {
//        showSpinner()
        let viewController = OtpPasswordController(email: email)
        navigationController?.pushViewController(viewController, animated: false)
    }
}

// MARK: - RecoveryPasswordViewEventsRespondable

extension RecoveryPasswordController: RecoveryPasswordViewEventsRespondable {
    func onConfirmButtonTap(email: String) {
        sendOtp(email: email)
    }

}
