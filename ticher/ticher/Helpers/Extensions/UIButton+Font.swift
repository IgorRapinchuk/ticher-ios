//
//  UIButton+Font.swift
//  FKN
//
//  Created by likosoft on 07.05.2022.
//

import UIKit

extension UIButton {
    func adjustsFontSizeToFitWidth() {
        titleLabel?.numberOfLines = 1
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.lineBreakMode = .byClipping
    }
}
