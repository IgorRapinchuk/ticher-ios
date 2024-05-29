
import UIKit
import AVFoundation
import FloatingPanel

// MARK: - Types

enum BarItem: Int {
    case home
    case dairy
    case yoga
    case materials
    case statistic
    
    var title: String {
        switch self {
        case .home:
            "Главная"
        case .dairy:
            "Дневник"
        case .yoga:
            "Курсы йоги"
        case .materials:
            "Материалы"
        case .statistic:
            "Статистика"
        }
    }
    
    var image: UIImage {
        switch self {
        case .home:
            UIImage(named: "mainTabBar") ?? UIImage()
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .yoga:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .statistic:
            UIImage(named: "statisticTabBar") ?? UIImage()
        }
    }
    
    var selectedImage: UIImage {
        switch self {
        case .home:
            UIImage(named: "mainTabBar") ?? UIImage()
        case .dairy:
            UIImage(named: "diaryTabBar") ?? UIImage()
        case .yoga:
            UIImage(named: "yogaTabBar") ?? UIImage()
        case .materials:
            UIImage(named: "materialsTabBar") ?? UIImage()
        case .statistic:
            UIImage(named: "statisticTabBar") ?? UIImage()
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
            makeViewController(for: .home),
            makeViewController(for: .dairy),
            makeViewController(for: .yoga),
            makeViewController(for: .materials),
            makeViewController(for: .statistic)
        ]
        viewControllers = tabBarList
        selectedIndex = BarItem.dairy.rawValue
    }
    
    private func makeViewController(for type: BarItem) -> UIViewController {
        let tabBarItem = UITabBarItem(title: type.title, image: type.image, selectedImage: nil)
        let viewController: UIViewController
        switch type {
        case .home:
            viewController = UIViewController()
            viewController.view.backgroundColor = .green
        case .dairy:
            viewController = UIViewController()
            viewController.view.backgroundColor = .red
        case .yoga:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .materials:
            viewController = UIViewController()
            viewController.view.backgroundColor = .blue
        case .statistic:
            viewController = UIViewController()
            viewController.view.backgroundColor = .yellow
        }
        viewController.tabBarItem = tabBarItem
        let navigationController = MainNavigationController(rootViewController: viewController)
        return navigationController
    }
}
