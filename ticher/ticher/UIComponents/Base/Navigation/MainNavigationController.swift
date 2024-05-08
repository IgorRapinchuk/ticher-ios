//
//  MainNavigationController.swift
//  Prinston
//
//  Created by LikoSoft on 24.12.2020.
//

import UIKit
import Foundation

/// Контроллер навигации с прозрачным навбаром
final class MainNavigationController: UINavigationController {
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return topViewController?.preferredStatusBarStyle ?? super.preferredStatusBarStyle
    }
    
    // MARK: - Init

    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
        configureAppearance()
    }

    override init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) {
        super.init(navigationBarClass: navigationBarClass, toolbarClass: toolbarClass)
        configureAppearance()
    }

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        configureAppearance()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        configureAppearance()
    }

    // MARK: - Private
    
    private func configureAppearance() {
        delegate = self
        let navigationBar = UINavigationBar.appearance(
            whenContainedInInstancesOf: [MainNavigationController.self]
        )
        MainNavigationBar.configureAppearance(navigationBar)
        modalPresentationStyle = .fullScreen
        hideSpinner()
        NotificationCenter.default.addObserver(self, selector: #selector(logout), name: .logout, object: nil)
    }
    
    @objc private func logout() {
        TokenKeychainStorage.clearTokens()
        let viewController = UIViewController()
        setViewControllers([viewController], animated: true)
    }
}

// MARK: - UINavigationControllerDelegate

extension MainNavigationController: UINavigationControllerDelegate {
    func navigationController(
        _: UINavigationController,
        willShow viewController: UIViewController,
        animated _: Bool
    ) {
        let backButton = BackBarButtonItem(title: "", style: UIBarButtonItem.Style.plain, target: nil, action: nil)
        viewController.navigationItem.backBarButtonItem = backButton
        UINavigationBar.appearance().backIndicatorImage = UIImage(named: "navigationBarArrow")
        UINavigationBar.appearance().backIndicatorTransitionMaskImage = UIImage(named: "navigationBarArrow")
    }
    
}

final class BackBarButtonItem: UIBarButtonItem {
    override var menu: UIMenu? {
        set {}
        get { return super.menu }
    }
}
