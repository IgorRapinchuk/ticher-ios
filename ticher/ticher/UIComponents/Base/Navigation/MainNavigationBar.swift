//
//  MainNavigationBar.swift
//  Prinston
//
//  Created by LikoSoft on 24.12.2020.
//

import UIKit

final class MainNavigationBar: UINavigationBar {
    // MARK: -

    override init(frame: CGRect) {
        super.init(frame: frame)
        MainNavigationBar.configureAppearance(self)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        MainNavigationBar.configureAppearance(self)
    }

    // MARK: - Public

    class func configureAppearance(_ navigationBar: UINavigationBar) {
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 18, weight: .medium)
        ]
        navigationBar.titleTextAttributes = attributes
        let appearance = UINavigationBarAppearance()
        appearance.backButtonAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.clear]
        appearance.backButtonAppearance.disabled.titleTextAttributes = [.foregroundColor: UIColor.clear]
        appearance.backButtonAppearance.highlighted.titleTextAttributes = [.foregroundColor: UIColor.clear]
        appearance.backButtonAppearance.focused.titleTextAttributes = [.foregroundColor: UIColor.clear]
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = .clear
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = navigationBar.standardAppearance
        
    }
}
