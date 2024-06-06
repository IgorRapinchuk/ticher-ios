
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .black,
            barTintColor: .white,
            textColor: .black,
            isTranslucent: true,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class FoodDiaryViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiaryView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    private var currentDate = Date()
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configureCalories(with: CircularProgressHeaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "calories") ?? UIImage(),
            title: "0",
            subtitle: "калорий из 3000",
            progress: 0.3
        ))
        
        contentView.configureProteins(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "proteins") ?? UIImage(),
            title: "Белки",
            subtitle: NSAttributedString(string: "100/300 г").addDifferentColor(stringToColor: "/300 г", color: .lightGray),
            progress: 0.3
        ))
        
        contentView.configureFats(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "fats") ?? UIImage(),
            title: "Жиры",
            subtitle: NSAttributedString(string: "100/300 г").addDifferentColor(stringToColor: "/300 г", color: .lightGray),
            progress: 0.7
        ))
        
        contentView.configureCarbohydrates(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "carbohydrates") ?? UIImage(),
            title: "Углеводы",
            subtitle: NSAttributedString(string: "100/300 г").addDifferentColor(stringToColor: "/300 г", color: .lightGray),
            progress: 0.2
        ))
        
//        contentView.setLoadingState()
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
        navigationController?.topViewController?.navigationItem.title = MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
        
        let attrs = [
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 16)!
        ]

        UINavigationBar.appearance().titleTextAttributes = attrs
        
        navigationController?.topViewController?.navigationItem.leftBarButtonItem =  UIBarButtonItem(
            image: UIImage(named: "arrowLeft")?.withTintColor(.bgGray),
            style: .plain,
            target: self,
            action: #selector(tapBackButton)
        )

        navigationController?.topViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "calendar"),
            style: .plain,
            target: self,
            action: #selector(tapCalendarButton)
        )
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false) 
    }
    
    private func showFoodDiaryInfoView() {
        let viewController = OnboardingSelectableViewController()
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .bgGray
            }
        )
        floatingPanel.set(contentViewController: viewController)
        navigationController?.present(floatingPanel, animated: true, completion: nil)
    }
    
    @objc private func tapCalendarButton() {
    }
    
    @objc private func tapBackButton() {
        currentDate = currentDate.dateByAddingDays(-1)
        navigationController?.topViewController?.navigationItem.title = MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
    }
}

// MARK: - Network

private extension FoodDiaryViewController {
    private func obtainFoodDiary() {
        showSpinner()
    }
}


