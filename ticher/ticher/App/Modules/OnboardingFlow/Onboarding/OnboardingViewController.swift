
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
            isTranslucent: true,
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
    private var isGenderEntered = false
    private var isAgeEntered = false
    private var isWeightEntered = false
    private var isHeightEntered = false
    private var tabCount = 8
    private var page = 1
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: OnboardingView.ViewModel(
            selectableViewModel: OnboardingType.getSelectableAll()
        ))
        contentView.configureProgressBar(
            headerImage: UIImage(named: "onboardingStep\(page)") ?? UIImage(),
            viewModel: OnboardingNavigationBarView.ViewModel(
                title: OnboardingType(rawValue: page)?.getTitleString() ?? String(),
                tabCountText: "\(page)/\(tabCount)",
                tabCount: tabCount,
                page: page
            )
        )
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
        showSpinner()
        onboardingNetwork.sendOnboardingData(userOnboarding: userOnboarding) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case .success(let user):
                let user = user
                // TODO: - Добавить сохранение токена по порхождению онбординга
                let viewController = AccountCreatedViewController()
                self?.navigationController?.pushViewController(viewController, animated: true)
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - OnboardingViewEventsRespondable

extension OnboardingViewController: OnboardingViewEventsRespondable {
    func onContinueButtonTap() {
        let isLastPage = userOnboarding.healthProblems
        ? page == OnboardingType.goal.rawValue
        : page == OnboardingWithoutHealthType.goal.rawValue
        
        tabCount = userOnboarding.healthProblems ? 9 : 8
        
        if isLastPage {
            obtainOnboarding()
        } else {
            
            if page == OnboardingType.health.rawValue && userOnboarding.healthProblems {
                contentView.setHealthViewHidden(false)
            } else if page == OnboardingType.health.rawValue && !userOnboarding.healthProblems {
                contentView.setHealthViewHidden(true)
            }
            
            page += 1
            
            contentView.setContentOffset(isNext: true, page: page)
            
            let image = userOnboarding.healthProblems
            ? OnboardingType(rawValue: page)?.getImage() ?? UIImage()
            : OnboardingWithoutHealthType(rawValue: page)?.getImage() ?? UIImage()
            
            let title = userOnboarding.healthProblems
            ? OnboardingType(rawValue: page)?.getTitleString() ?? String()
            : OnboardingWithoutHealthType(rawValue: page)?.getTitleString() ?? String()
            
            contentView.configureProgressBar(
                headerImage: image,
                viewModel: OnboardingNavigationBarView.ViewModel(
                    title: title,
                    tabCountText: "\(page)/\(tabCount)",
                    tabCount: tabCount,
                    page: page
                )
            )
        }
    }
    
    func selectedPosition(_ position: OnboardingFirstStep, text: String) {
        switch position {
        case .gender:
            showGenderView()
        case .weight:
            userOnboarding.weight = Int(text) ?? .zero
        case .age:
            userOnboarding.age = Int(text) ?? .zero
        case .height:
            userOnboarding.height = Int(text) ?? .zero
        }
    }
    
    func onPreviousButtonTap() {
        let isFirstPage = userOnboarding.healthProblems
        ? page == OnboardingType.metric.rawValue
        : page == OnboardingWithoutHealthType.metric.rawValue
        
        tabCount = userOnboarding.healthProblems ? 9 : 8
        
        if isFirstPage {
            navigationController?.popViewController(animated: true)
        } else {
            
            if page == OnboardingType.health.rawValue && userOnboarding.healthProblems {
                contentView.setHealthViewHidden(false)
            }
            
            page -= 1
            
            contentView.setContentOffset(isNext: false, page: page)
            
            let image = userOnboarding.healthProblems
            ? OnboardingType(rawValue: page)?.getImage() ?? UIImage()
            : OnboardingWithoutHealthType(rawValue: page)?.getImage() ?? UIImage()
            
            let title = userOnboarding.healthProblems
            ? OnboardingType(rawValue: page)?.getTitleString() ?? String()
            : OnboardingWithoutHealthType(rawValue: page)?.getTitleString() ?? String()
            
            contentView.configureProgressBar(
                headerImage: image,
                viewModel: OnboardingNavigationBarView.ViewModel(
                    title: title,
                    tabCountText: "\(page)/\(tabCount)",
                    tabCount: tabCount,
                    page: page
                )
            )
        }
    }
}

// MARK: - OnboardingFirstStepViewEventsRespondable

extension OnboardingViewController: OnboardingFirstStepViewEventsRespondable {
    
    func selectedPosition(id: Int, text: String) {
        switch OnboardingFirstStep(rawValue: id) {
        case .weight:
            isWeightEntered = text != ""
            userOnboarding.weight = Int(text) ?? .zero
        case .age:
            isAgeEntered = text != ""
            userOnboarding.age = Int(text) ?? .zero
        case .height:
            isHeightEntered = text != ""
            userOnboarding.height = Int(text) ?? .zero
        default:
            break
        }
        contentView.setContinueButtonEnabled(isGenderEntered && isAgeEntered && isWeightEntered && isHeightEntered)
    }
    
    func tapGenderView() {
        showGenderView()
    }
}

// MARK: - OnboardingSelectableViewControllerDelegate

extension OnboardingViewController: OnboardingSelectableViewControllerDelegate {
    func onSelectButtonTap(id: Int) {
        userOnboarding.gender = id
        isGenderEntered = true
        contentView.setGender(OnboardingGender(rawValue: id) ?? .female)
        contentView.setContinueButtonEnabled(isGenderEntered && isAgeEntered && isWeightEntered && isHeightEntered)
    }
}

// MARK: - OnboardingSelectableStepViewEventsRespondable

extension OnboardingViewController: OnboardingSelectableStepViewEventsRespondable {
    func selectedPosition(type: OnboardingType?, selectedVariant: Int?) {
        switch type {
        case .activity:
            userOnboarding.activity = selectedVariant ?? .zero
        case .want:
            userOnboarding.steps = selectedVariant ?? .zero
        case .sport:
            userOnboarding.sport = selectedVariant ?? .zero
        case .sleep:
            userOnboarding.sleep = selectedVariant ?? .zero
        case .health:
            userOnboarding.healthProblems = selectedVariant == .zero
        case .stress:
            userOnboarding.stress = selectedVariant ?? .zero
        case .goal:
            userOnboarding.goal = selectedVariant ?? .zero
        default:
            break
        }
        contentView.setContinueButtonEnabled(true)
    }
}

// MARK: - OnboardingHealthStepViewEventsRespondable

extension OnboardingViewController: OnboardingHealthStepViewEventsRespondable {
    func sendedInfo(text: String) {
        userOnboarding.healthProblemDescription = text
        contentView.setContinueButtonEnabled(true)
    }
    
    func tapDiseaseView() {
        // TODO
    }
}
