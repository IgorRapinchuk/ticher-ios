//
//  UIViewController+Navigation.swift
//  Prinston
//
//  Created by LikoSoft on 24.12.2020.
//

import UIKit

/**
 Расширение, упрощающее работу с контроллерами.
 */
extension UIViewController {
    /// Структура, настраивающая свойства navigationBar
    struct NavigationBarConfiguration {
        /// Отвечает за цвет элементов внутри NavigationBar
        let tintColor: UIColor?
        /// Отвечает за цвет бэкграунда  внутри NavigationBar
        let barTintColor: UIColor?
        /// Цвет текста элементов внутри NavigationBar
        let textColor: UIColor?
        /// Прозрачный ли NavigationBar, влияет на фрейм view, если false, то view
        /// будет начинаться от NavigationBar, а safeArea = 0, в ином случае
        /// view будет лежать под navigationBar
        let isTranslucent: Bool
        /// Применять если хотите чтобы в бэкграунде была картинка, не анимируемое проперти
        /// Если хотите установить цвет, то используйте barTintColor
        let backgroundImage: UIImage?
        /// Картинка для тени внизу NavigationBar
        let shadowImage: UIImage?

        init(
            tintColor: UIColor?,
            barTintColor: UIColor?,
            textColor: UIColor?,
            isTranslucent: Bool,
            backgroundImage: UIImage?,
            shadowImage: UIImage?
        ) {
            self.tintColor = tintColor
            self.barTintColor = barTintColor
            self.textColor = textColor
            self.isTranslucent = isTranslucent
            self.backgroundImage = backgroundImage
            self.shadowImage = shadowImage
        }
    }
    
    static func getStatusBarHeight() -> CGFloat {
        let window = UIApplication.shared.windows.filter { $0.isKeyWindow }.first
        let statusBarHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        return statusBarHeight
    }


    /// Возвращает текущую конфигурации UINavigationBar
    var navigationBarConfiguration: NavigationBarConfiguration? {
        guard let navigationBar = navigationController?.navigationBar else { return nil }
        let textColor = navigationBar.titleTextAttributes?[.foregroundColor] as? UIColor
        return .init(
            tintColor: navigationBar.tintColor,
            barTintColor: navigationBar.barTintColor,
            textColor: textColor,
            isTranslucent: navigationBar.isTranslucent,
            backgroundImage: navigationBar.backgroundImage(for: .default),
            shadowImage: navigationBar.shadowImage
        )
    }
    
    /// Выставление свойств navigationBar. Вызывать во viewWillAppear / viewWillDisappear
    ///
    /// - Parameters:
    ///   - configuration: структура с параметрами свойств navigationBar
    ///   - coordinatedTransition: с учётом transitionCoordinator
    func setNavigationBarTint(
        with configuration: NavigationBarConfiguration,
        coordinatedTransition: Bool = true,
        barStyle: UIBarStyle = .black
    ) {
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.backButtonTitle = ""
        navigationController?.navigationItem.backButtonTitle = ""
        let tintBlock = {
            guard let navigationBar = self.navigationController?.navigationBar else { return }

            navigationBar.isTranslucent = configuration.isTranslucent
            navigationBar.barTintColor = configuration.barTintColor
            navigationBar.tintColor = configuration.tintColor
            navigationBar.barStyle = barStyle

            if #available(iOS 15.0, *) {
                let appearance = UINavigationBarAppearance()
                if configuration.isTranslucent {
                    appearance.configureWithTransparentBackground()
                } else {
                    appearance.configureWithOpaqueBackground()
                }
                
                appearance.setBackIndicatorImage(UIImage(named: "navigationBarArrow"), transitionMaskImage: UIImage(named: "navigationBarArrow"))
                appearance.backgroundColor = configuration.barTintColor
                appearance.backgroundImage = configuration.backgroundImage
                appearance.shadowImage = configuration.shadowImage
                appearance.shadowColor = .clear
                appearance.titleTextAttributes = [
                    NSAttributedString.Key.foregroundColor: UIColor.black,
                    NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 16)!
                ]

                navigationBar.standardAppearance = appearance
                navigationBar.compactAppearance = appearance
                navigationBar.scrollEdgeAppearance = appearance
                navigationBar.compactScrollEdgeAppearance = appearance
                if let textColor = configuration.textColor {
                    navigationBar.titleTextAttributes?[.foregroundColor] = textColor
                }
            } else {
                navigationBar.setBackgroundImage(configuration.backgroundImage, for: .default)
                navigationBar.shadowImage = configuration.shadowImage
                if let textColor = configuration.textColor {
                    navigationBar.titleTextAttributes?[.foregroundColor] = textColor
                }
            }

            self.navigationController?.setNeedsStatusBarAppearanceUpdate()
        }
        if coordinatedTransition {
            transitionCoordinator?.animate(
                alongsideTransition: { _ in tintBlock() },
                completion: nil
            )
        } else {
            tintBlock()
        }
    }
}
