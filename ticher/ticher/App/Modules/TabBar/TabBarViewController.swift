
import UIKit
import AVFoundation
import FloatingPanel

// MARK: - Types

enum BarItem: Int {
    case dairy
    case materials
    case measurements
    case recommendations
    case chat
    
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
        case .chat:
            "Чат"
        }
    }
    
    var image: UIImage {
        switch self {
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .measurements:
            UIImage(named: "addMeasurements") ?? UIImage()
        case .recommendations:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .chat:
            UIImage(named: "chatTabBar") ?? UIImage()
        }
    }
    
    var selectedImage: UIImage {
        switch self {
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .measurements:
            UIImage(named: "addMeasurements") ?? UIImage()
        case .recommendations:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .chat:
            UIImage(named: "chatTabBar") ?? UIImage()
        }
    }
}

final class TabBarController: UITabBarController {
    
    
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    // MARK: - Public Methods
    
    // MARK: - Private Methods
    
    private func setupControllers() {
        let tabBarList = [
            makeViewController(for: .dairy),
            makeViewController(for: .materials),
            makeViewController(for: .measurements),
            makeViewController(for: .recommendations),
            makeViewController(for: .chat)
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
            viewController.view.backgroundColor = .green
        case .materials:
            viewController = FoodDiaryViewController()
        case .measurements:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .recommendations:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .chat:
            viewController = UIViewController()
            viewController.view.backgroundColor = .yellow
        }
        viewController.tabBarItem = tabBarItem
        let navigationController = MainNavigationController(rootViewController: viewController)
        return navigationController
    }
}
