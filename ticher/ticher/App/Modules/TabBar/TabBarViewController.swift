
import UIKit
import AVFoundation
import FloatingPanel

// MARK: - Grid

private extension Grid {
    var space56: CGFloat { 56 }
    var space62: CGFloat { 62 }
    var space26: CGFloat { 26 }
}

// MARK: - Types

enum BarItem: Int {
    case dairy
    case materials
    case measurements
    case recommendations
    case statistic
    
    var title: String {
        switch self {
        case .dairy:
            "Дневник"
        case .materials:
            "Материалы"
        case .measurements:
            "Измерения"
        case .recommendations:
            "Рекомендации"
        case .statistic:
            "Cтатистика"
        }
    }
    
    var image: UIImage {
        switch self {
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .measurements:
            UIImage()
        case .recommendations:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .statistic:
            UIImage(named: "statisticTabBar") ?? UIImage()
        }
    }
    
    var selectedImage: UIImage {
        switch self {
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .measurements:
            UIImage()
        case .recommendations:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .statistic:
            UIImage(named: "statisticTabBar")?.withTintColor(UIColor("9BA4AC")) ?? UIImage()
        }
    }
}

final class TabBarController: UITabBarController {
    
    // MARK: - Private Properties
    
    private lazy var middleButton = UIButton().then {
        $0.layer.cornerRadius = grid.space62 / 2
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.backgroundColor = .white
        $0.addTarget(self, action: #selector(didPressMiddleButton), for: .touchUpInside)
    }
    
    private lazy var heartImageView = UIImageView().then {
        $0.image = UIImage(named: "addMeasurements")
        $0.tintColor = .white
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    // MARK: - Public Properties
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tabBar.isTranslucent = false
        tabBar.tintColor = .violet
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = tabBar.standardAppearance
        }
        setupControllers()
        makeUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    // MARK: - Public Methods
    
    // MARK: - Private Methods
    
    private func makeUI() {
        tabBar.addSubview(middleButton)
        middleButton.addSubview(heartImageView)
        
        middleButton.snp.makeConstraints { make in
            make.height.width.equalTo(grid.space62)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(-grid.space26)
        }
        
        heartImageView.snp.makeConstraints { make in
            make.height.width.equalTo(grid.space56)
            make.center.equalToSuperview()
        }
    }
    
    @objc private func didPressMiddleButton() {
        selectedIndex = 2
    }
    
    private func setupControllers() {
        let tabBarList = [
            makeViewController(for: .dairy),
            makeViewController(for: .materials),
            makeViewController(for: .measurements),
            makeViewController(for: .recommendations),
            makeViewController(for: .statistic)
        ]
        viewControllers = tabBarList
        selectedIndex = BarItem.dairy.rawValue
    }
    
    private func makeViewController(for type: BarItem) -> UIViewController {
        let tabBarItem = UITabBarItem(title: type.title, image: type.image, selectedImage: nil)
        let viewController: UIViewController
        switch type {
        case .dairy:
            viewController = FoodDiaryViewController()
        case .materials:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .measurements:
            viewController = MeasureViewController()
        case .recommendations:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .statistic:
            viewController = StatisticViewController()
        }
        viewController.tabBarItem = tabBarItem
        let navigationController = MainNavigationController(rootViewController: viewController)
        return navigationController
    }
}
