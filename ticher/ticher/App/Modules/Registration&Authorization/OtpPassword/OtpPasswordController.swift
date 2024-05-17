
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

final class OtpPasswordController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = OtpPasswordView()
    
    // MARK: - Init
    
    init(email: String) {
        self.email = email
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let email: String
    private let authorizationNetwork = AuthorizationNetwork()
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: OtpPasswordView.ViewModel(email: email))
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
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
}

// MARK: - Network

private extension OtpPasswordController {
    private func sendOtp() {
//        showSpinner()
        // TODO
    }
}

// MARK: - OtpPasswordViewEventsRespondable

extension OtpPasswordController: OtpPasswordViewEventsRespondable {
    func onContinueButtonTap(code: String) {
        
    }
}
