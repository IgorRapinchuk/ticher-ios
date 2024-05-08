//
//  ViewStyle.swift
//  FKN
//
//  Created by LikoSoft on 15.02.2022.
//

import UIKit

/// Стиль тени для кнопок
struct ShadowStyle {
    /// Стиль тени
    var appearance: UIView.ShadowAppearance
    /// Cкругление тени
    var cornerRadius: CGFloat
    
    init(appearance: UIView.ShadowAppearance, cornerRadius: CGFloat) {
        self.appearance = appearance
        self.cornerRadius = cornerRadius
    }
}

/// Стиль рамки для вью
 struct BorderStyle {
    /// Цвет рамки
    var color: UIColor
    /// Ширина рамки
    var width: CGFloat

    init(color: UIColor, width: CGFloat) {
        self.color = color
        self.width = width
    }
}

/// Протокол для описания стиля вью
 protocol ViewStyle {
    /// Cкругление вью
    static var cornerRadius: CGFloat? { get }
    /// Стиль края вью
    static var borderStyle: BorderStyle? { get }
    /// Стиль тени вью
    static var shadowStyle: ShadowStyle? { get }
}

extension ViewStyle {
    static var cornerRadius: CGFloat? { nil }
    static var borderStyle: BorderStyle? { nil }
    static var shadowStyle: ShadowStyle? { nil }
}
