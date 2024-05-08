//
//  UIStackView+Extension.swift
//  Prinston
//
//  Created by LikoSoft on 29.04.2021.
//

import UIKit

/// Расширение для стеквью
extension UIStackView {
    func removeAllArrangedViews() {
        arrangedSubviews.forEach {
            $0.removeFromSuperview()
            self.removeArrangedSubview($0)
        }
    }
}
