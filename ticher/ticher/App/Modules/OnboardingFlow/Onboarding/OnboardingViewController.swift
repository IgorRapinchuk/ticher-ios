
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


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
    private var userOnboarding = UserOnboarding()
    private var gender = Int()
    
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
    
    private func showGenderView() {
        let viewController = OnboardingSelectableViewController().then {
            $0.delegate = self
            $0.configure(with: OnboardingSelectableViewController.ViewModel(
                title: "Ваш пол",
                checkboxViewModels: [
                    OnboardingSelectableView.ViewModel(id: .zero, title: "Женщина"),
                    OnboardingSelectableView.ViewModel(id: 1, title: "Мужчина")
                ]
            ))
        }
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .grayShadowColor }
        )
        floatingPanel.set(contentViewController: viewController)
        navigationController?.present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - Network

private extension OnboardingViewController {
    private func obtainOnboarding() {
    }
}

// MARK: - OnboardingViewEventsRespondable

extension OnboardingViewController: OnboardingViewEventsRespondable {
    func tapGender() {
        showGenderView()
    }
    
    func onPreviousButtonTap() {
        navigationController?.popViewController(animated: true)
    }
    
    func onContinueButtonTap(user: UserOnboarding) {
        userOnboarding = user
        userOnboarding.gender = gender
    }
}

// MARK: - OnboardingSelectableViewControllerDelegate

extension OnboardingViewController: OnboardingSelectableViewControllerDelegate {
    func onSelectButtonTap(id: Int) {
        gender = id
        contentView.setGender(OnboardingGender(rawValue: id) ?? .female)
    }
}
