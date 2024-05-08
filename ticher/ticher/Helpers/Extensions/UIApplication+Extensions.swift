//
//  UIApplication+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 22.12.2022.
//

import UIKit

extension UIApplication {
    class func getTopViewController(_ viewController: UIViewController?) -> UIViewController? {
        let baseViewController: UIViewController? = viewController ?? UIApplication.shared.windows.first { $0.isKeyWindow }?.rootViewController
        if let navigationController = baseViewController as? UINavigationController {
            return getTopViewController(navigationController.visibleViewController)
        } else
            if let tabViewController = baseViewController as? UITabBarController,
            let selectedViewController = tabViewController.selectedViewController {
            return getTopViewController(selectedViewController)
        } else if let presented = baseViewController?.presentedViewController {
            return getTopViewController(presented)
        }
        return baseViewController
    }
}
