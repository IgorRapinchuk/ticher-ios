
import UIKit
import Moya
import AuthenticationServices


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .white,
            barTintColor: .clear,
            textColor: .clear,
            isTranslucent: false,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class OnboardingViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = OnboardingView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let onboardingNetwork = OnboardingNetwork()
    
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
        navigationController?.setNavigationBarHidden(true, animated: true)
//        navigationController?.topViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
//            title: "Пропустить",
//            style: .plain,
//            target: self,
//            action: #selector(tapSkipButton)
//        )
//        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    @objc private func tapSkipButton() {
        dismiss(animated: true)
    }
}

// MARK: - Network

private extension RegistrationPrivateInfoViewController {
    private func obtainOnboarding() {
    }
}

// MARK: - OnboardingViewEventsRespondable

extension OnboardingViewController: OnboardingViewEventsRespondable {
    func onPreviousButtonTap() {
        navigationController?.popViewController(animated: true)
    }
    
    func onContinueButtonTap(user: UserOnboarding) {
    }
}
